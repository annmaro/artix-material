return {
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    opts = {},
  },
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      vim.diagnostic.config({
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.HINT] = " ",
            [vim.diagnostic.severity.INFO] = " ",
          },
        },
        underline = true,
        update_in_insert = false,
        virtual_text = true,
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
          end
        end,
      })

      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      local servers = {
        "rust_analyzer",
        "pyright",
        "lua_ls",
        "bashls",
        "html",
        "cssls",
      }

      require("mason-lspconfig").setup({
        ensure_installed = servers,
        automatic_enable = false,
      })

      local all_servers = vim.list_extend({ "nixd" }, servers)
      for _, server in ipairs(all_servers) do
        if vim.lsp.config then
          vim.lsp.config(server, { capabilities = capabilities })
          vim.lsp.enable(server)
        else
          require("lspconfig")[server].setup({ capabilities = capabilities })
        end
      end
    end,
  },
  {
    "folke/trouble.nvim",
    cmd = { "Trouble", "TodoTrouble" },
    opts = {},
  },
  {
    "ray-x/lsp_signature.nvim",
    event = "LspAttach",
    opts = {},
  },
  {
    "nvimdev/lspsaga.nvim",
    event = "LspAttach",
    opts = {
      ui = {
        code_action = "",
      },
      lightbulb = {
        sign = false,
        virtual_text = true,
      },
      symbol_in_winbar = {
        enable = false,
      },
    },
  },
  {
    "jmbuhr/otter.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = {
      buffers = {
        set_filetype = true,
      },
      lsp = {
        diagnostic_update_event = { "BufWritePost", "InsertLeave" },
      },
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "echasnovski/mini.nvim",
    },
    opts = {
      render_modes = true,
    },
  },
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = {
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback",
      },
      formatters_by_ft = {
        nix = { "nixfmt" },
        rust = { "rustfmt" },
        python = { "ruff_format" },
        lua = { "stylua" },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = {
        python = { "ruff" },
      }
      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },
}
