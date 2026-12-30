--!strict
-- Key bindings, key modes and what to start on an empty workspace. The
-- counterpart of linux/desktop/hypr/keymaps* and workspace-rules.lua.
--
-- SUPER is Caps Lock, like on Linux (caps:super): Karabiner makes it the three
-- modifiers of the right side. OmniWM tells the sides apart, so Alt, Control and
-- Shift stay available next to it. "Left Option+Right Option" means that both
-- are down.

-- Paths of the programs, from omniwm.nix
local apps = require("./apps")

local cmd = omniwm.cmd

local function super(modifiers: { alt: boolean?, control: boolean?, shift: boolean? }): string
    return (if modifiers.control then "Left Control+" else "") .. "Right Control+"
        .. (if modifiers.alt then "Left Option+" else "") .. "Right Option+"
        .. (if modifiers.shift then "Shift+" else "") .. "Right Command+"
end
local SUPER = super({})
local SUPER_SHIFT = super({ shift = true })
local SUPER_CONTROL = super({ control = true })
local SUPER_ALT = super({ alt = true })
local SUPER_ALT_SHIFT = super({ alt = true, shift = true })

type Direction = "left" | "right" | "up" | "down"
local directions: { [string]: Direction } = {
    H = "left", J = "down", K = "up", L = "right",
    ["Left Arrow"] = "left", ["Down Arrow"] = "down", ["Up Arrow"] = "up", ["Right Arrow"] = "right",
}

-- 1 to 10 on 1…0 and 11 to 20 on F1…F10; with Alt 21 to 30 and 31 to 40
local workspaceKeys: { [string]: number } = {}
for number = 1, 10 do
    workspaceKeys[tostring(number % 10)] = number
    workspaceKeys["F" .. number] = 10 + number
end

local firefox, kitty = "org.mozilla.firefox", "net.kovidgoyal.kitty"

----------------------------------------------------------------- the shell

-- Panels of the shell are key modes, see below. The shell shows the one whose
-- mode is on, on this screen.
local function currentDisplay(ctx: ConfigLookups): string
    for _, monitor in ctx.monitors or {} do
        if monitor.current then
            return "display:" .. monitor.id
        end
    end
    return ""
end

local function tell(ctx: ConfigLookups, name: string, value: string?)
    omniwm.dispatch("shell", "trigger", "desktop", name, currentDisplay(ctx) .. " " .. (value or ""))
end

local whereReads: { ConfigRead } = { "monitors", "details" }

local currentMode = "normal"

local function panel(name: string, enter: ConfigAction, before: ((ConfigContext) -> ())?): ConfigFunction
    return function(ctx)
        if currentMode == name then
            omniwm.dispatch(cmd.exitKeyboardMode())
            return
        end
        omniwm.dispatch("shell", "set", "display", currentDisplay(ctx))
        tell(ctx, "panel", name)
        if before then
            before(ctx)
        end
        omniwm.dispatch(enter)
    end
end

------------------------------------------------------- special workspaces

type Special = { slot: number, name: string, key: string, bundleId: string, argv: { string } }

-- Scratchpads take their place: windows that show above any workspace. Keep in
-- sync with shell/desktop/lib/specials.luau and the labels in settings.luau.
local specials: { Special } = {
    { slot = 1, name = "magic", key = "S", bundleId = kitty, argv = { apps.kitty, "--single-instance" } },
    { slot = 2, name = "music", key = "M", bundleId = firefox, argv = { apps.firefox, "--new-window", "https://music.youtube.com" } },
    { slot = 3, name = "btop", key = "B", bundleId = kitty, argv = { apps.kitty, "--single-instance", apps.btop } },
    { slot = 4, name = "intelligence", key = "I", bundleId = firefox, argv = {
        apps.firefox, "--new-window", "https://claude.ai/new", "https://gemini.google.com/app", "https://antigravity.google.com/remote",
    } },
}

-- A special workspace whose first window is still starting
local expected: { special: Special, before: number }? = nil

local function pads(ctx: ConfigLookups): { ConfigBarScratchpad }
    local list = {}
    local bar = ctx.workspaceBar
    for _, display in if bar then bar.displays else {} do
        for _, pad in display.scratchpads do
            list[#list + 1] = pad
        end
    end
    return list
end

local function toggleSpecial(special: Special): ConfigFunction
    return function(ctx)
        for _, pad in pads(ctx) do
            if pad.index == special.slot and #pad.windows > 0 then
                omniwm.dispatch(cmd.scratchpad("toggle", special.slot))
                return
            end
        end
        if expected and expected.special == special and os.time() < expected.before then
            return
        end
        expected = { special = special, before = os.time() + 15 }
        omniwm.launch(special.argv)
    end
end

-- Closes the special workspace in front, like hide_special_on_workspace_change.
local function hideSpecial(ctx: ConfigLookups)
    for _, pad in pads(ctx) do
        if pad.visible then
            local focused = false
            for _, app in pad.windows do
                focused = focused or app.focused
            end
            -- Without the focus, the first toggle only gives it back.
            for _ = 1, if focused then 1 else 2 do
                omniwm.dispatch(cmd.scratchpad("toggle", pad.index))
            end
            return
        end
    end
end

omniwm.on("window.open", function(event)
    local waiting = expected
    local id = event.id :: string?
    if not waiting or os.time() >= waiting.before or event.bundleId ~= waiting.special.bundleId or not id then
        return
    end
    expected = nil
    omniwm.dispatch("window", "assign-to-scratchpad", id, waiting.special.slot)
    omniwm.dispatch(cmd.scratchpad("toggle", waiting.special.slot))
    for _, monitor in event.monitors or {} do
        local area = monitor.workingFrame
        if monitor.current and area then
            -- As big as it would be alone on a workspace
            omniwm.dispatch("window", "set-floating-frame", id, area)
        end
    end
end, { reads = { "monitors", "frames", "details" }, filter = { bundleId = { firefox, kitty } } })

----------------------------------------------------------------- workspaces

-- What to start when going to one of these without windows (on_created_empty)
local onEmpty: { [string]: { string } } = {
    ["1"] = { apps.firefox, "--new-window" },
    ["2"] = { apps.firefox, "--new-window", "https://discord.com/channels/@me", "https://web.whatsapp.com", "https://mail.google.com" },
    ["3"] = { apps.firefox, "--new-window", "https://calendar.google.com", "https://tasks.google.com", "https://contacts.google.com" },
    ["4"] = { apps.kitty, "--single-instance", "/bin/zsh", "-lc", `{apps.tmux} attach || {apps.tmux} new-session -s home` },
    ["5"] = { apps.firefox, "--new-window", "https://github.com", "https://gitea.lightjack.de" },
}
-- When something was last started there, as windows take a moment to show up
local startedAt: { [string]: number } = {}

omniwm.on("workspace.active", function(event)
    for _, workspace in event.workspaces or {} do
        local argv = onEmpty[workspace.name]
        local counts = workspace.windowCounts
        -- A special workspace counts for the one it was last shown on.
        local empty = counts and counts.total == counts.scratchpad
        if workspace.current and argv and empty and os.time() - (startedAt[workspace.name] or 0) > 15 then
            startedAt[workspace.name] = os.time()
            omniwm.launch(argv)
        end
    end
end, { reads = { "workspaces", "details" } })

local function go(action: ConfigAction): ConfigFunction
    return function(ctx)
        hideSpecial(ctx)
        omniwm.dispatch(action)
    end
end
local barReads: { ConfigRead } = { "workspaceBar" }

------------------------------------------------------------ in every mode

local bind = omniwm.keymap.set

bind(SUPER .. "B", omniwm.act.launch({ apps.firefox, "--new-window" }))
bind(SUPER .. "Q", omniwm.act.launch({ apps.kitty, "--single-instance" }))
bind(SUPER .. "E", omniwm.act.launch({ "/bin/sh", "-c", "open ~" }))
bind(SUPER_SHIFT .. "F", cmd.toggleFocusedWindowFloating())
bind(SUPER .. "Space", cmd.openCommandPalette("applications"))
bind(SUPER .. "V", cmd.openCommandPalette("clipboard"))
-- F13 is what Print is called on a Mac. MacBooks have neither.
bind("F13", omniwm.act.launch({ "/usr/bin/open", "-g", "shottr://grab/area" }))
bind(SUPER_SHIFT .. "P", omniwm.act.launch({ "/usr/bin/open", "-g", "shottr://grab/area" }))
bind(SUPER .. "X", omniwm.act.launch({ "/usr/bin/open", "-a", "Digital Color Meter" }))

bind(SUPER_SHIFT .. "M", function(ctx) tell(ctx, "session", "logout") end, { reads = whereReads })
bind(SUPER .. "Backslash", function(ctx) tell(ctx, "session", "lock") end, { reads = whereReads })
bind(SUPER .. "C", cmd.closeFocusedWindow())
bind(SUPER_SHIFT .. "C", function(ctx)
    for _, window in ctx.workspaceWindows or {} do
        if window.id == ctx.windowId and window.pid then
            omniwm.launch({ "/bin/kill", "-9", tostring(window.pid) })
        end
    end
end, { reads = { "workspaceWindows", "details" } })
bind(SUPER .. "F", cmd.toggleFullscreen())

for key, direction in directions do
    bind(SUPER_CONTROL .. key, cmd.focus(direction))
    bind(SUPER_ALT .. key, cmd.focus(direction))
end
for key, number in workspaceKeys do
    bind(SUPER .. key, go(cmd.switchWorkspace("anywhere", number)), { reads = barReads })
    bind(SUPER_ALT .. key, go(cmd.switchWorkspace("anywhere", 20 + number)), { reads = barReads })
    bind(SUPER_SHIFT .. key, cmd.moveToWorkspace(number))
    bind(SUPER_ALT_SHIFT .. key, cmd.moveToWorkspace(20 + number))
end
for _, key in { "H", "Left Arrow" } do
    bind(SUPER .. key, go(cmd.switchWorkspace("prev")), { reads = barReads })
end
for _, key in { "L", "Right Arrow" } do
    bind(SUPER .. key, go(cmd.switchWorkspace("next")), { reads = barReads })
end

for _, special in specials do
    bind(SUPER_ALT .. special.key, toggleSpecial(special), { reads = barReads })
    omniwm.command("Special workspace: " .. special.name, toggleSpecial(special), { reads = barReads })
end
bind(SUPER_SHIFT .. "S", cmd.scratchpad("assign", 1))

-- Karabiner turns the media keys into these, so that macOS doesn't show its own
-- sliders on top of the ones of the shell.
for chord, key in {
    ["Right Option+F16"] = "brightness-up", ["Right Shift+F16"] = "brightness-down",
    ["Right Option+F19"] = "volume-up", ["Right Shift+F19"] = "volume-down",
} :: { [string]: string } do
    bind(chord, function(ctx) tell(ctx, "key", key) end, { reads = whereReads, repeatWhileHeld = true })
end
for chord, key in {
    ["Right Option+F17"] = "next", ["Right Shift+F17"] = "previous", ["Right Option+F18"] = "play", ["Right Option+F20"] = "mute",
} :: { [string]: string } do
    bind(chord, function(ctx) tell(ctx, "key", key) end, { reads = whereReads })
end

------------------------------------------------------------------- modes

-- Like the submaps of Hyprland. Escape leaves them; other than there, keys
-- without a binding go to the window and don't leave the mode.
local modes: { [string]: ConfigAction } = {}
for _, name in { "resize", "move", "workspace", "config", "config-wallpaper", "config-shell" } do
    modes[name] = omniwm.keymap.mode(name)
end
bind(SUPER .. "R", modes.resize)
bind(SUPER .. "M", modes.move)
bind(SUPER .. "W", modes.workspace)
bind(SUPER .. "O", modes.config)

for key, direction in directions do
    bind(key, cmd.resizeDirection(direction), { mode = "resize", repeatWhileHeld = true })
    bind(key, cmd.move(direction), { mode = "move" })
end
for key, number in workspaceKeys do
    bind(key, cmd.moveToWorkspace(number), { mode = "move" })
    bind("Option+" .. key, cmd.moveToWorkspace(20 + number), { mode = "move" })
    bind(key, go(cmd.switchWorkspace("anywhere", number)), { mode = "workspace", label = `Workspace {number}`, reads = barReads })
    bind("Option+" .. key, go(cmd.switchWorkspace("anywhere", 20 + number)),
        { mode = "workspace", label = `Workspace {20 + number}`, reads = barReads })
    -- A mode takes 64 keys, which leaves none for Shift with F1 to F10 and with
    -- Alt. The mode "move" has them all.
    if number <= 10 then
        bind("Shift+" .. key, cmd.moveToWorkspace(number), { mode = "workspace" })
    end
end
for key, where in { H = "prev", ["Left Arrow"] = "prev", L = "next", ["Right Arrow"] = "next" } :: { [string]: string } do
    if where == "prev" then
        bind(key, go(cmd.switchWorkspace("prev")), { mode = "workspace", label = "Previous workspace", reads = barReads })
        bind("Shift+" .. key, cmd.moveToWorkspace("up"), { mode = "workspace" })
    else
        bind(key, go(cmd.switchWorkspace("next")), { mode = "workspace", label = "Next workspace", reads = barReads })
        bind("Shift+" .. key, cmd.moveToWorkspace("down"), { mode = "workspace" })
    end
end

local function thenLeave(argv: { string }, notice: string): ConfigFunction
    return function()
        omniwm.launch(argv)
        omniwm.notify(notice)
        omniwm.dispatch(cmd.exitKeyboardMode())
    end
end
bind("W", modes["config-wallpaper"], { mode = "config" })
bind("B", modes["config-shell"], { mode = "config" })
bind("R", thenLeave({ apps.wallpaper }, "Next wallpaper"), { mode = "config-wallpaper", label = "Next wallpaper" })
bind("R", thenLeave({ "/bin/sh", "-c", `/bin/launchctl kickstart -k "gui/$(id -u)/{apps.agent}"` }, "Restarting OmniWM"),
    { mode = "config-shell", label = "Restart OmniWM" })

-- The panels of the shell
local playerMode = omniwm.keymap.mode("player")
local missionMode = omniwm.keymap.mode("mission-control")
local notificationsMode = omniwm.keymap.mode("notifications")
local emojiMode = omniwm.keymap.mode("emoji")

-- Lists what runs for Mission Control, again and again while it is open. Each
-- opening counts, so that an earlier one doesn't go on next to it.
local opened = 0
local function measure(opening: number)
    omniwm.launch({ "/bin/ps", "-Aceo", "pcpu=,pmem=,comm=", "-r" }, function(result)
        local lines = {}
        for line in string.gmatch(result.stdout, "[^\n]+") do
            local cpu, memory, name = string.match(line, "^%s*(%S+)%s+(%S+)%s+(.+)$")
            if not name then
                continue
            end
            lines[#lines + 1] = `{string.sub(name, 1, 60)}\t{cpu}\t{memory}`
            if #lines == 14 then
                break
            end
        end
        omniwm.dispatch("shell", "set", "processes", table.concat(lines, "\n"))
        omniwm.timer({ afterSeconds = 3 }, function()
            if currentMode == "mission-control" and opening == opened then
                measure(opening)
            end
        end)
    end)
end

local showPlayer = panel("player", playerMode)
local showMission = panel("mission-control", missionMode)
local showNotifications = panel("notifications", notificationsMode)
local showEmoji = panel("emoji", emojiMode, function(ctx) tell(ctx, "emoji-open") end)

bind(SUPER .. "P", showPlayer, { reads = whereReads })
bind(SUPER .. "I", showMission, { reads = whereReads })
bind(SUPER .. "N", showNotifications, { reads = whereReads })
bind(SUPER .. "Period", showEmoji, { reads = whereReads })

for chord, key in {
    Space = "play", H = "previous", ["Left Arrow"] = "previous", L = "next", ["Right Arrow"] = "next",
} :: { [string]: string } do
    bind(chord, function(ctx) tell(ctx, "key", key) end, { mode = "player", label = key, reads = whereReads })
end
for chord, key in { K = "volume-up", ["Up Arrow"] = "volume-up", J = "volume-down",
    ["Down Arrow"] = "volume-down" } :: { [string]: string } do
    bind(chord, function(ctx) tell(ctx, "key", key) end, { mode = "player", label = key, reads = whereReads, repeatWhileHeld = true })
end
-- A mode needs a key.
bind("Q", cmd.exitKeyboardMode(), { mode = "mission-control" })
bind("Q", cmd.exitKeyboardMode(), { mode = "notifications" })
for chord, step in { ["Left Arrow"] = "-1 0", ["Right Arrow"] = "1 0", ["Up Arrow"] = "0 -1",
    ["Down Arrow"] = "0 1" } :: { [string]: string } do
    bind(chord, function(ctx) tell(ctx, "emoji-move", step) end, { mode = "emoji", label = "Move", reads = whereReads, repeatWhileHeld = true })
end

omniwm.on("keybinds.submap", function(event)
    currentMode = event.name
    omniwm.dispatch("shell", "set", "mode", event.name)
    if event.name == "mission-control" then
        opened += 1
        measure(opened)
    end
end)

----------------------------------------------------- in the launcher

omniwm.command("Notifications", showNotifications, { reads = whereReads })
omniwm.command("Music player", showPlayer, { reads = whereReads })
omniwm.command("Mission Control", showMission, { reads = whereReads })
omniwm.command("Next wallpaper", function() omniwm.launch({ apps.wallpaper }) end)
omniwm.command("Pip", function(ctx) tell(ctx, "pip") end, { reads = whereReads })
