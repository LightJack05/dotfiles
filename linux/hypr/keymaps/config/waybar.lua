local M = {}

function M.define_submap()
    hl.define_submap("CONFIG/WAYBAR", function()
        hl.bind("escape", hl.dsp.submap("reset"))
        hl.bind("catchall", hl.dsp.submap("reset"))

        hl.bind("r", hl.dsp.exec_cmd([[bash -c "systemctl --user reset-failed waybar; systemctl --user reload-or-restart waybar; hyprctl notify 1 4000 0 ' Reloading waybar... '"]]))
        hl.bind("c", hl.dsp.exec_cmd([[bash -c "systemctl --user kill --kill-whom=main -s SIGUSR1 waybar; hyprctl notify 1 4000 0 ' Toggled waybar visibility... '"]]))

    end)
end

return M
