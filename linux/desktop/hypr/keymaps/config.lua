local wallpaper  = require("keymaps.config.wallpaper")
local shell      = require("keymaps.config.shell")

hl.define_submap("CONFIG", function()
    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("catchall", hl.dsp.submap("reset"))

    hl.bind("w", hl.dsp.submap("CONFIG/WALLPAPER"))
    hl.bind("b", hl.dsp.submap("CONFIG/SHELL"))

end)

wallpaper.define_submap()
shell.define_submap()
