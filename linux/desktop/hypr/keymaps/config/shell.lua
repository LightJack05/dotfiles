local M = {}

function M.define_submap()
    hl.define_submap("CONFIG/SHELL", function()
        hl.bind("escape", hl.dsp.submap("reset"))
        hl.bind("catchall", hl.dsp.submap("reset"))

        hl.bind("r", hl.dsp.exec_cmd([[bash -c "systemctl --user reset-failed quickshell; systemctl --user restart quickshell; hyprctl notify 1 4000 0 ' Restarted the shell '"]]))
        hl.bind("c", hl.dsp.exec_cmd("quickshell -c desktop ipc call shell toggle"))

    end)
end

return M
