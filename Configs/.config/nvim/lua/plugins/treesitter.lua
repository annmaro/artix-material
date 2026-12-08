return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter-textobjects",
      "windwp/nvim-ts-autotag",
    },
    config = function()
      local ensure_installed = {
        "nix",
        "rust",
        "python",
        "markdown",
        "markdown_inline",
        "bash",
        "lua",
        "html",
        "css",
        "http",
        "tsx",
        "typescript",
        "javascript",
        "json",
        "toml",
        "yaml",
      }

      local ok, configs = pcall(require, "nvim-treesitter.configs")
      if ok then
        configs.setup({
          ensure_installed = ensure_installed,
          highlight = { enable = true },
          textobjects = { enable = true },
        })
      else
        require("nvim-treesitter").setup({
          ensure_installed = ensure_installed,
        })
      end

      require("nvim-ts-autotag").setup()
    end,
  },
}
