local function lsp_name()
  local clients = vim.lsp.get_clients { bufnr = 0 }
  if #clients == 0 then
    return ""
  end
  local names = {}
  for _, client in ipairs(clients) do
    table.insert(names, client.name)
  end
  return " " .. table.concat(names, ", ")
end

require("lualine").setup {
  options = {
    icons_enabled = true,
    theme = "tokyonight",
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
    globalstatus = true,
    disabled_filetypes = {
      statusline = { "alpha", "dashboard" },
    },
  },
  sections = {
    lualine_a = {
      {
        "mode",
        fmt = function(str)
          return str:sub(1, 1)
        end,
      },
    },
    lualine_b = {
      { "branch", icon = "" },
      {
        "diff",
        symbols = { added = "+", modified = "~", removed = "-" },
      },
    },
    lualine_c = {
      {
        "filename",
        path = 1,
        symbols = { modified = " ●", readonly = " 󰌾", unnamed = "[No Name]" },
      },
    },
    lualine_x = {
      {
        "diagnostics",
        symbols = { error = " ", warn = " ", info = " ", hint = " " },
      },
      { lsp_name },
      { "filetype", icon_only = true, padding = { left = 1, right = 1 } },
    },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
}
