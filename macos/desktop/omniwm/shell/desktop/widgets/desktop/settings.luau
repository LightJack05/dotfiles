-- What OmniWM offers under Settings > Styles & Widgets > Island. The file
-- shell.luau is read-only, so change the values there.
return {
    options = {
        layout = { type = "choice", title = "Layout", default = "frame", choices = { "frame" } },
        playful = { type = "boolean", title = "Hops and wobbles", default = true },
        pip = { type = "boolean", title = "Pip drops by", default = true },
        announce = { type = "boolean", title = "Announce new tracks", default = true },
    },
}
