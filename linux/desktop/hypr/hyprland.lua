hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
-- The theme and cursor variables come from Home Manager (linux/desktop/theme).

hl.config({
    render = {
        cm_auto_hdr = true,
        cm_sdr_eotf = "gamma22",
    },
})

local home = os.getenv("HOME") or ""

local function path_exists(p)
    local f = io.open(p, "r")
    if f then f:close() return true end
    return false
end

-- 10-bit screen capture. Forcing RGBA10 yields 10-bit/HDR screencasts but breaks
-- screensharing in apps that can't negotiate 10-bit. It's the only genuinely
-- machine-specific setting, so rather than a per-device config we opt in locally:
-- on a machine whose display + apps support it (e.g. the desktop), run once:
--   touch ~/.config/hypr/enable-10bit-capture
if path_exists(home .. "/.config/hypr/enable-10bit-capture") then
    hl.env("PIPEWIRE_CAPTURE_FORMAT", "RGBA10")
end

-- display.lua is generated at runtime by hyprmonitormanager.
require("display")
require("workspace-rules")
require("keymaps")

-- quickshell, hypridle etc. are systemd user services (linux/desktop/session in the
-- dotfiles). Hyprland itself imports the environment into systemd and starts
-- graphical-session.target. The polkit agent's unit comes from the OS.
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
end)

hl.config({
    input = {
        kb_layout  = "us_custom",
        kb_variant = "us_custom",
        kb_model   = "",
        kb_options = "caps:super",
        kb_rules   = "",

        follow_mouse  = 1,
        accel_profile = "flat",

        touchpad = {
            drag_lock      = false,
            natural_scroll = true,
            scroll_factor  = 0.15,
        },

        sensitivity  = 1.0,
        repeat_delay = 200,
    },
})

hl.config({
    general = {
        no_focus_fallback = true,
        border_size       = 0,
        gaps_in           = 2,
        gaps_out          = 4,

        col = {
            active_border   = "rgba(eeeeeeFF)",
            inactive_border = "rgba(31324433)",
        },

        layout         = "dwindle",
        allow_tearing  = false,
        resize_on_border = true,
    },
})

hl.config({
    decoration = {
        rounding = 7,

        blur = {
            enabled          = true,
            size             = 9,
            passes           = 5,
            ignore_opacity   = true,
            new_optimizations = true,
        },

        shadow = {
            enabled      = false,
            range        = 20,
            render_power = 2,
            sharp        = false,
            color        = "rgba(eeeeeebb)",
            color_inactive = "rgba(00000000)",
            offset       = "0 0",
            scale        = 0.99,
        },

        dim_inactive    = true,
        dim_strength    = 0.3,
        inactive_opacity = 1,
    },
})

hl.config({ animations = { enabled = true } })

hl.config({
    binds = {
        -- Going to a workspace, also the current one, closes a special one above it.
        hide_special_on_workspace_change = true,
    }
})

hl.config({
    cursor = {
        no_hardware_cursors = 1,
    }
})

-- The curves and times of the shell (quickshell/shell/config/Theme.qml): things
-- arrive with a bounce and leave quickly without one. With x at thirds, a bezier
-- is the same as Qt's OutBack with overshoot s = 3 * (y1 - 1), or OutCubic for 0.
hl.curve("bounce",     { type = "bezier", points = { {1/3, 1.4333}, {2/3, 1} } })
-- For long distances, where the full bounce would shoot too far.
hl.curve("softBounce", { type = "bezier", points = { {1/3, 1.3},    {2/3, 1} } })
hl.curve("leave",      { type = "bezier", points = { {1/3, 1},      {2/3, 1} } })

-- Speeds are in tenths of a second.
hl.animation({ leaf = "windowsIn",        enabled = true, speed = 2.8, bezier = "bounce",     style = "popin 85%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 1.6, bezier = "leave",      style = "popin 85%" })
hl.animation({ leaf = "windowsMove",      enabled = true, speed = 2.8, bezier = "softBounce" })
hl.animation({ leaf = "layersIn",         enabled = true, speed = 2.8, bezier = "bounce",     style = "popin 85%" })
hl.animation({ leaf = "layersOut",        enabled = true, speed = 1.6, bezier = "leave",      style = "popin 85%" })
-- Switching happens all the time, so it only hints at the direction.
hl.animation({ leaf = "workspaces",       enabled = true, speed = 1.8, bezier = "bounce",     style = "slidefade 12%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 1.6, bezier = "bounce",     style = "slidefadevert 12%" })
hl.animation({ leaf = "fade",             enabled = true, speed = 1.6, bezier = "leave" })
hl.animation({ leaf = "border",           enabled = true, speed = 1.6, bezier = "leave" })

hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    gestures = {
        workspace_swipe_invert       = true,
        workspace_swipe_cancel_ratio = 0.1,
        workspace_swipe_touch        = true,
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

hl.config({
    misc = {
        force_default_wallpaper = 2,
        -- Dragged windows stick to the pointer instead of bouncing after it.
        animate_manual_resizes  = false,
    },
})

hl.layer_rule({
    name      = "diable-animation-wallpaper",
    animation = "none",
    no_anim   = true,
    match     = { namespace = "hyprpaper" },
})

hl.layer_rule({
    name      = "layerrule-1",
    animation = "none",
    no_anim   = true,
    match     = { namespace = "selection" },
})

-- Lights and shooting stars, which come and go all the time.
hl.layer_rule({
    name    = "layerrule-quickshell-life",
    no_anim = true,
    match   = { namespace = "quickshell-life" },
})

-- The shell animates itself, and its layer covers the whole screen.
hl.layer_rule({
    name         = "layerrule-quickshell",
    blur         = true,
    -- Blur only the wallpaper, not the windows. Otherwise the parts above windows
    -- have another color than the bar.
    xray         = true,
    -- Not behind the faint pixels of smoothed edges, where the blur would cover
    -- the border below. Must stay under the opacity of the frame.
    ignore_alpha = 0.3,
    no_anim      = true,
    match        = { namespace = "quickshell" },
})

hl.config({
    xwayland = {
        force_zero_scaling = false,
    },
})

hl.window_rule({
    name           = "supress_maximize",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

-- Like the shell, blur only the wallpaper, also when floating above windows.
hl.window_rule({
    name  = "translucentXray",
    match = { class = "^(kitty|firefox)$" },
    xray  = true,
})

hl.window_rule({
    name  = "floatSatty",
    match = { class = "com.gabm.satty" },
    float = true,
})

hl.window_rule({
    name  = "floatZenityHyprMonitorManager",
    match = { class = "zenity", title = "HyprMonitorManager" },
    float = true,
})

hl.window_rule({
    name  = "floatNwgDisplays",
    match = { class = "nwg-displays" },
    float = true,
})
