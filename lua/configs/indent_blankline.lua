local ibl = require "ibl"
local hooks = require "ibl.hooks"

local function apply_indent_highlights()
  vim.api.nvim_set_hl(0, "IblIndent", { fg = "#292e42", nocombine = true })
  vim.api.nvim_set_hl(0, "IblScope", { fg = "#7aa2f7", nocombine = true })
end

hooks.register(hooks.type.HIGHLIGHT_SETUP, apply_indent_highlights)

vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "*",
  callback = apply_indent_highlights,
})

ibl.setup {
  indent = {
    char = "│",
    highlight = "IblIndent",
  },
  scope = {
    enabled = true,
    char = "│",
    highlight = "IblScope",
    show_start = false,
    show_end = false,
  },
  exclude = {
    filetypes = {
      "help",
      "lazy",
      "mason",
      "neo-tree",
      "notify",
      "noice",
    },
  },
}

apply_indent_highlights()
