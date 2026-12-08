return {
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    opts = {
      suggestion = { enabled = true, auto_trigger = true },
      panel = { enabled = false },
    },
  },
  {
    "yetone/avante.nvim",
    event = "VeryLazy",
    version = false,
    build = "make",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "zbirenbaum/copilot.lua",
      "ColinKennedy/mega.cmdparse",
      "ColinKennedy/mega.logging",
    },
    opts = {
      provider = "gemini",
      auto_suggestions_provider = "gemini",
      providers = {
        gemini = {
          __inherited_from = "openai",
          endpoint = "https://generativelanguage.googleapis.com/v1beta/openai/",
          model = "gemini-3.1-pro-preview",
          api_key_name = "GEMINI_API_KEY",
          timeout = 30000,
        },
        copilot = {
          model = "gpt-4o",
        },
      },
    },
  },
}
