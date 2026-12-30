--!strict
-- OmniWM's settings: the counterpart of linux/desktop/hypr/hyprland.lua. Only
-- what differs from the defaults. The key bindings are in init.luau.
--
-- This file is a link into the Nix store, so OmniWM's settings window can show
-- the values but not change them. Edit it here and switch.
--
-- An unknown key makes OmniWM reject the whole file. Check with
-- ./check.sh before using something new.

local apps = require("./apps")

local names = { "1: Web", "2: Comms", "3: Mission Control", "4: Tmux", "5: GitWeb" }

-- Hyprland creates workspaces as needed, OmniWM wants to know them: 1 to 40, as
-- many as there are keys for. Each belongs to a screen; the second half goes to
-- a second one, if there is one.
local workspaces = {}
for number = 1, 40 do
    workspaces[number] = {
        id = string.format("D0711E5A-0000-4000-8000-%012d", number),
        name = tostring(number),
        displayName = names[number],
        layoutType = "dwindle",
        monitorAssignment = { type = if number <= 20 then "main" else "secondary" },
    }
end

-- Super and a button of the mouse, like in Hyprland. Moving needs OmniWM 0.9.6.
local gestures: any = {
    mouseResizeModifier = "controlOptionCommand",
    -- Only for the Niri layout, and it would need the same three fingers.
    scrollEnabled = false,
    workspaceSwipeEnabled = true,
    workspaceSwipeFingerCount = 3,
    workspaceSwipeAxis = "horizontal",
    workspaceSwipeEdgeBehavior = "none",
}
if apps.modifierDrag then
    gestures.mouseMoveModifier = "controlOptionCommand"
end

local settings: OmniWMSettings = {
    general = {
        defaultLayoutType = "dwindle",
        animationsEnabled = true,
        -- Needs Screen Recording. Without it, switching is instant.
        slideWorkspaceSwitches = true,
        workspaceSwitchWrapAround = false,
        -- omniwmctl
        ipcEnabled = true,
        -- Comes with nixpkgs.
        updateChecksEnabled = false,
    },
    focus = {
        followsMouse = true,
        crossesMonitorAtEdge = true,
        moveCrossesMonitorAtEdge = true,
        -- Go along with a window that moves to another workspace.
        followsWindowToMonitor = true,
    },
    -- The distance to the edges comes from the shell (island.room in shell.luau).
    gaps = { size = 4 },
    borders = {
        enabled = false,
        inactiveWindowDimming = { enabled = true, direction = "dark", strength = 0.3 },
    },
    gestures = gestures,
    -- The shell in shell/desktop. It draws everything on the island; the bar has
    -- to be on for it to reserve space.
    island = { enabled = true },
    workspaceBar = { enabled = true, hideEmptyWorkspaces = false },
    -- The special workspaces, see init.luau
    scratchpads = {
        labels = { ["1"] = "magic", ["2"] = "music", ["3"] = "btop", ["4"] = "intelligence" },
    },
    clipboard = { historyEnabled = true },
    -- Apps whose icons move from the menu bar into the bar of the shell. macOS
    -- doesn't tell which there are, so list them here. Only for apps that this
    -- desktop brings: the icon can stay hidden after switching to another profile.
    hiddenBar = { enabled = true, hiddenBundleIDs = { "cc.ffitch.shottr" } },
    commandPalette = { openExpanded = true },
    launcher = { shell = "zsh", terminal = "kitty" },
    quakeTerminal = { enabled = false },
    hotkeys = {
        -- All others are unassigned when they are not listed.
        { id = "undo", binding = "Unassigned" },
        { id = "redo", binding = "Unassigned" },
    },
    workspaces = workspaces :: any,
    appRules = {
        -- The screenshot editor, like Satty on Linux
        { bundleId = "cc.ffitch.shottr", layout = "float" },
        { bundleId = "com.apple.systempreferences", layout = "float" },
        { bundleId = "com.apple.DigitalColorMeter", layout = "float" },
    },
}

return settings
