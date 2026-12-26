{ pkgs, lib, ... }:

let
  # Each value is the server's `vim.lsp.config` table; {} means nvim-lspconfig's
  # defaults. Servers are looked up on PATH (home.packages below or a dev shell).
  lspServers = {
    # The filetype is detected in lua/config/ansible.lua. Roles are often edited
    # standalone, so fall back to the repo root; nested lists express priority.
    ansiblels.root_markers = [
      [
        "ansible.cfg"
        ".ansible-lint"
        "galaxy.yml"
      ]
      [ ".git" ]
    ];

    bashls = { };
    biome = { };
    clangd = { };
    cssls = { };
    jsonls = { };
    lua_ls = { };
    omnisharp = { };
    pyright = { };
    rust_analyzer = { };
    texlab = { };
    ts_ls = { };

    ltex = {
      cmd_env.JAVA_OPTS = "-Djdk.xml.totalEntitySizeLimit=0";
      settings.ltex.language = "en-US";
    };

    yamlls.settings.yaml.schemaStore.enable = true;

    # Go, for e2e tests in Kubebuilder
    gopls = {
      init_options.semanticTokens = true;
      settings.gopls = {
        buildFlags = [ "-tags=e2e" ];
        semanticTokens = true;
      };
    };

    nil_ls.settings."nil".formatting.command = [ "nixfmt" "--indent" "4" ];
  };

  lspServerNamesLua = "{ ${lib.concatMapStringsSep ", " (n: ''"${n}"'') (builtins.attrNames lspServers)} }";
in

{
  programs.nixvim = {
    enable = true;

    # Use home-manager's nixpkgs instead of nixvim's pinned one.
    nixpkgs.pkgs = pkgs;

    globals = {
      mapleader = " ";
      maplocalleader = "\\";
    };

    extraPlugins = with pkgs.vimPlugins; [
      telescope-nvim
      plenary-nvim

      undotree
      nvim-tree-lua
      nvim-web-devicons
      lualine-nvim
      indent-blankline-nvim
      mini-nvim # provides mini.indentscope
      neogen

      nvim-cmp
      cmp-nvim-lsp
      cmp_luasnip
      luasnip
      friendly-snippets

      nvim-dap
      nvim-dap-ui
      nvim-nio
    ];

    # Only for its default server configs; `lsp.servers` below does the setup.
    plugins.lspconfig.enable = true;

    lsp.servers = lib.mapAttrs (_: serverConfig: {
      enable = true;
      package = null;
      activate = false; # `vim.lsp.enable()` is called by the guard below instead
      config = serverConfig;
    }) lspServers;

    # Enable only the servers whose binary is on PATH.
    lsp.luaConfig.post = ''
      for _, name in ipairs(${lspServerNamesLua}) do
        local ok, cfg = pcall(function() return vim.lsp.config[name] end)
        local cmd = (ok and cfg) and cfg.cmd or nil
        local exe = type(cmd) == "table" and cmd[1] or nil
        if exe and vim.fn.executable(exe) == 1 then
          vim.lsp.enable(name)
        end
      end
    '';

    extraFiles = {
      "lua/config/init.lua".source = ./lua/config/init.lua;
      "lua/config/editor.lua".source = ./lua/config/editor.lua;
      "lua/config/keymap.lua".source = ./lua/config/keymap.lua;
      "lua/config/theme.lua".source = ./lua/config/theme.lua;
      "lua/config/lualine.lua".source = ./lua/config/lualine.lua;
      "lua/config/nvim-tree.lua".source = ./lua/config/nvim-tree.lua;
      "lua/config/undotree.lua".source = ./lua/config/undotree.lua;
      "lua/config/telescope.lua".source = ./lua/config/telescope.lua;
      "lua/config/neogen.lua".source = ./lua/config/neogen.lua;
      "lua/config/indent-blankline.lua".source = ./lua/config/indent-blankline.lua;
      "lua/config/indent-scope.lua".source = ./lua/config/indent-scope.lua;
      "lua/config/signatureHelp.lua".source = ./lua/config/signatureHelp.lua;
      "lua/config/ansible.lua".source = ./lua/config/ansible.lua;
      "lua/config/nvim-cmp.lua".source = ./lua/config/nvim-cmp.lua;
      "lua/config/luasnip.lua".source = ./lua/config/luasnip.lua;
      "lua/config/dap.lua".source = ./lua/config/dap.lua;
    };

    extraConfigLua = ''
      require("config")
    '';
  };

  home.packages = with pkgs; [
    ripgrep # for telescope
    nil
    nixfmt
    lua-language-server
    bash-language-server
  ];
}
