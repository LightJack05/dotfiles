-- Plugins and LSP servers are set up in apps/nvim/nvim.nix.

require("config.editor")
require("config.keymap")

require("config.theme")
require("config.lualine")
require("config.nvim-tree")
require("config.undotree")

require("config.telescope")
require("config.neogen")
require("config.indent-blankline")
require("config.indent-scope")
require("config.signatureHelp")
require("config.ansible")

require("config.nvim-cmp")
require("config.luasnip")

require("config.dap")
