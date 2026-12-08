local M = {}

function M.apply()
  local ok, matugen = pcall(require, "matugen_theme")
  if not ok or not matugen.colors then
    return
  end

  if type(matugen.setup) == "function" then
    matugen.setup()
  end

  local c = matugen.colors
  local surface = c.bg
  local on_surface = c.fg
  local primary = c.primary
  local on_primary = c.on_primary
  local secondary = c.secondary
  local tertiary = c.tertiary
  local err = c.error

  local highlights = {
    NormalNC = { fg = on_surface, bg = surface },
    Search = { fg = on_surface, bg = secondary },
    IncSearch = { fg = on_primary, bg = primary },
    StatusLineNC = { fg = secondary, bg = surface },
    Title = { fg = primary, bold = true },
    Directory = { fg = primary },
    Statement = { fg = primary },
    Constant = { fg = tertiary },
    Number = { fg = tertiary },
    Boolean = { fg = tertiary },
    DiagnosticError = { fg = err },
    DiagnosticWarn = { fg = tertiary },
    DiagnosticInfo = { fg = secondary },
    DiagnosticHint = { fg = primary },

    -- Dashboard
    DashboardHeader = { fg = primary, bold = true },
    DashboardFooter = { fg = tertiary, italic = true },
    DashboardDesc = { fg = on_surface },
    DashboardKey = { fg = tertiary, bold = true },
    DashboardIcon = { fg = secondary },
    DashboardShortCut = { fg = tertiary },
    DashboardProjectTitle = { fg = primary, bold = true },
    DashboardProjectTitleIcon = { fg = primary },
    DashboardProjectIcon = { fg = secondary },
    DashboardMruTitle = { fg = primary, bold = true },
    DashboardMruIcon = { fg = primary },
    DashboardFiles = { fg = on_surface },
    DashboardShortCutIcon = { fg = secondary },
  }

  for group, style in pairs(highlights) do
    vim.api.nvim_set_hl(0, group, style)
  end
end

function M.setup()
  vim.api.nvim_create_autocmd("ColorScheme", {
    callback = M.apply,
  })
  M.apply()
end

return M
