return {
  {
    "echasnovski/mini.nvim",
    version = false,
    config = function()
      require("mini.ai").setup()
      require("mini.comment").setup()
      require("mini.icons").setup()
      MiniIcons.mock_nvim_web_devicons()
      require("mini.indentscope").setup()
      require("mini.pairs").setup()
      require("mini.diff").setup()
      require("mini.git").setup()
      require("mini.jump2d").setup()
      require("mini.statusline").setup()
      require("mini.surround").setup()

      local miniclue = require("mini.clue")
      miniclue.setup({
        triggers = {
          { mode = "n", keys = "<Leader>" },
          { mode = "x", keys = "<Leader>" },
          { mode = "n", keys = "g" },
          { mode = "x", keys = "g" },
          { mode = "n", keys = "'" },
          { mode = "n", keys = "`" },
          { mode = "n", keys = '"' },
          { mode = "i", keys = "<C-r>" },
          { mode = "c", keys = "<C-r>" },
          { mode = "n", keys = "<C-w>" },
          { mode = "n", keys = "z" },
        },
        clues = {
          miniclue.gen_clues.g(),
          miniclue.gen_clues.marks(),
          miniclue.gen_clues.registers(),
          miniclue.gen_clues.windows({ submode_resize = true }),
          miniclue.gen_clues.z(),
          { mode = "n", keys = "<Leader>a", desc = "+avante/ai" },
          { mode = "n", keys = "<Leader>f", desc = "+find" },
          { mode = "n", keys = "<Leader>s", desc = "+search" },
          { mode = "n", keys = "<Leader>t", desc = "+tools" },
          { mode = "n", keys = "<Leader>u", desc = "+ui" },
          { mode = "n", keys = "<Leader>l", desc = "+lsp" },
          { mode = "n", keys = "<Leader>x", desc = "+trouble" },
          { mode = "n", keys = "<Leader>!", desc = "shell" },
          { mode = "v", keys = "<Leader>!", desc = "shell" },
        },
        window = {
          delay = 300,
        },
      })
    end,
  },
}
