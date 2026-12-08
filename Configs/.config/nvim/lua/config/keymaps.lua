local map = vim.keymap.set

-- Jump2d
map("n", "s", "<cmd>lua MiniJump2d.start(MiniJump2d.builtin_opts.single_character)<cr>", { silent = true, desc = "Jump2d" })
map("n", "<C-tab>", "<cmd>bnext<cr>", { silent = true, desc = "Next Buffer" })

-- Format
map("n", "<leader>lf", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { silent = true, desc = "Format file" })

-- Terminal & Lazygit
map("n", "<leader>tt", "<cmd>lua Snacks.terminal.toggle()<cr>", { silent = true, desc = "Toggle terminal" })
map("n", "<leader>tf", "<cmd>lua Snacks.terminal.toggle(nil, { style = 'float' })<cr>", { silent = true, desc = "Toggle terminal (float)" })
map("n", "<leader>tg", "<cmd>lua Snacks.lazygit()<cr>", { silent = true, desc = "Lazygit" })

-- Avante AI
map({ "n", "v" }, "<leader>aa", "<cmd>AvanteAsk<CR>", { silent = true, desc = "Avante Ask" })
map("n", "<leader>af", "<cmd>AvanteFocus<CR>", { silent = true, desc = "Avante Focus" })
map("n", "<leader>ag", function()
  require("avante").setup({ provider = "gemini" })
  vim.notify("Avante provider: Gemini")
end, { silent = true, desc = "Switch Avante to Gemini" })
map("n", "<leader>ac", function()
  require("avante").setup({ provider = "copilot" })
  vim.notify("Avante provider: Copilot")
end, { silent = true, desc = "Switch Avante to Copilot" })

-- Diagnostics
map("n", "<leader>cd", vim.diagnostic.open_float, { silent = true, desc = "Line diagnostics" })
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { silent = true, desc = "Previous diagnostic" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { silent = true, desc = "Next diagnostic" })

-- UI Toggles
map("n", "<leader>uw", "<cmd>set wrap!<cr>", { silent = true, desc = "Toggle word wrapping" })
map("n", "<leader>ul", "<cmd>set linebreak!<cr>", { silent = true, desc = "Toggle linebreak" })
map("n", "<leader>us", "<cmd>set spell!<cr>", { silent = true, desc = "Toggle spell check" })
map("n", "<leader>uc", "<cmd>set cursorline!<cr>", { silent = true, desc = "Toggle cursorline" })
map("n", "<leader>un", "<cmd>set number!<cr>", { silent = true, desc = "Toggle line numbers" })
map("n", "<leader>ur", "<cmd>set relativenumber!<cr>", { silent = true, desc = "Toggle relative line numbers" })
map("n", "<leader>ut", "<cmd>set showtabline=2<cr>", { silent = true, desc = "Show tabline" })
map("n", "<leader>uT", "<cmd>set showtabline=0<cr>", { silent = true, desc = "Hide tabline" })

-- Todos (Trouble)
map("n", "<leader>xt", "<cmd>TodoTrouble<cr>", { silent = true, desc = "Todo (Trouble)" })

-- Shell command integration
map("n", "<leader>!", function()
  local cmd = vim.fn.input("Command: ")
  if cmd == "" then return end
  local lines = vim.fn.systemlist(cmd)
  while #lines > 0 and lines[#lines] == "" do
    table.remove(lines)
  end
  if #lines == 0 then return end
  vim.api.nvim_put(lines, "l", true, true)
end, { silent = true, desc = "Insert command output" })

map("v", "<leader>!", function()
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
  local input_text = table.concat(lines, "\n")

  local cmd = vim.fn.input("$ ")
  if cmd == "" then return end

  local result = vim.fn.system({ "bash", "-c", cmd }, input_text)
  local output = vim.split(result, "\n", { plain = true })
  if output[#output] == "" then table.remove(output) end
  if #output == 0 then return end

  vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, output)
end, { silent = true, desc = "Run command with selection" })

-- QOL Indent & Keep Selection
map("v", ">", ">gv", { silent = true, desc = "Indent and keep selection" })
map("v", "<", "<gv", { silent = true, desc = "Dedent and keep selection" })

-- Scroll and center
map({ "n", "v" }, "<C-d>", "<C-d>zz", { silent = true, desc = "Scroll down and center" })
map({ "n", "v" }, "<C-u>", "<C-u>zz", { silent = true, desc = "Scroll up and center" })

-- Window navigation
map("n", "<C-h>", "<C-w>h", { silent = true, desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { silent = true, desc = "Move to bottom window" })
map("n", "<C-k>", "<C-w>k", { silent = true, desc = "Move to top window" })
map("n", "<C-l>", "<C-w>l", { silent = true, desc = "Move to right window" })

-- Quick actions
map("n", "<leader>w", "<cmd>w<CR>", { silent = true, desc = "Save" })
map("n", "<leader>q", "<cmd>q<CR>", { silent = true, desc = "Quit" })
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr>", { silent = true, desc = "Save file" })
map("i", "<C-c>", "<Esc>", { silent = true, desc = "Leave insert mode" })

-- Visual-line navigation for soft-wrapped text
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Move down (visual line)" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Move up (visual line)" })

-- Disable Arrow Keys in Normal Mode
map("n", "<Up>", "<Nop>", { silent = true, desc = "Disable Up Arrow" })
map("n", "<Down>", "<Nop>", { silent = true, desc = "Disable Down Arrow" })
map("n", "<Left>", "<Nop>", { silent = true, desc = "Disable Left Arrow" })
map("n", "<Right>", "<Nop>", { silent = true, desc = "Disable Right Arrow" })
