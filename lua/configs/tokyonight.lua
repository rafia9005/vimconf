return {
  style = "night",
  transparent = true,
  styles = {
    comments = { italic = true },
    keywords = { italic = true },
    sidebars = "transparent",
    floats = "transparent",
  },
  on_highlights = function(hl, c)
    hl.NormalSB = { fg = c.fg_dark, bg = "NONE" }
    hl.NormalFloat = { fg = c.fg, bg = "NONE" }
    hl.WinSeparator = { fg = c.bg_highlight }
    hl.FloatBorder = { fg = c.bg_highlight, bg = "NONE" }
    hl.TelescopeNormal = { fg = c.fg, bg = "NONE" }
    hl.TelescopeBorder = { fg = c.bg_highlight, bg = "NONE" }
    hl.TelescopePromptBorder = { fg = c.bg_highlight, bg = "NONE" }
    hl.CursorLineNr = { fg = c.blue, bold = true }
  end,
}
