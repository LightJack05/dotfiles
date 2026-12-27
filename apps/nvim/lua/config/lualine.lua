-- The palette of the desktop shell.
local colors = {
    blue     = "#4c9dff",
    green    = "#3ecf7a",
    purple   = "#a07bff",
    red      = "#f2566b",
    orange   = "#ff8f4a",
    text     = "#eceff8",
    dark     = "#10121a",
    surface  = "#262936",
    muted    = "#737a96",
}

local theme = {
    normal = {
        a = { bg = colors.blue, fg = colors.dark, gui = "bold" },
        b = { bg = colors.surface, fg = colors.blue },
        c = { bg = "none", fg = colors.text },
    },
    insert = {
        a = { bg = colors.green, fg = colors.dark, gui = "bold" },
        b = { bg = colors.surface, fg = colors.green },
    },
    visual = {
        a = { bg = colors.purple, fg = colors.dark, gui = "bold" },
        b = { bg = colors.surface, fg = colors.purple },
    },
    replace = {
        a = { bg = colors.red, fg = colors.dark, gui = "bold" },
        b = { bg = colors.surface, fg = colors.red },
    },
    command = {
        a = { bg = colors.orange, fg = colors.dark, gui = "bold" },
        b = { bg = colors.surface, fg = colors.orange },
    },
    inactive = {
        a = { bg = colors.dark, fg = colors.blue },
        b = { bg = colors.dark, fg = colors.muted },
        c = { bg = "none", fg = colors.text },
    },
}


require("lualine").setup({
    options = {
        theme = theme,
        section_separators = '',
        component_separators = '',
        globalstatus = true,
    },
    sections = {
        lualine_a = { 'mode' },
        lualine_b = { 'branch', 'diff', 'diagnostics' },
        lualine_c = { { 'filename', path = 1 } },
        lualine_x = { 'encoding', 'fileformat', 'filetype' },
        lualine_y = { 'progress' },
        lualine_z = { 'location' },
    },
})
