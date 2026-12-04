# Neovim Tokyo Night Clean & Riced Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Redesign the Neovim configuration on top of NvChad v2.5 into a clean, cohesive, riced solid Tokyo Night (`night`) setup with zero overlapping UI layers.

**Architecture:** `folke/tokyonight.nvim` (`style = "night"`, `transparent = false`) serves as the single source of truth for highlights. NvChad's built-in `statusline`, `tabufline`, and `nvim-tree` are disabled so `lualine.nvim`, `bufferline.nvim`, `neo-tree.nvim`, `noice.nvim`, `indent-blankline.nvim`, and `smear-cursor.nvim` operate cleanly without conflicts.

**Tech Stack:** Neovim 0.12.6, Lua, NvChad v2.5, `lazy.nvim`, `folke/tokyonight.nvim`, `lualine.nvim`, `bufferline.nvim`, `neo-tree.nvim`, `telescope.nvim`, `indent-blankline.nvim`, `noice.nvim`, `nvim-notify`, `smear-cursor.nvim`.

## Global Constraints

- Base framework remains NvChad v2.5 (`lua/chadrc.lua`, `lazy.nvim`).
- Single theme source: `folke/tokyonight.nvim` with `style = "night"` and `transparent = false`.
- Preserve existing user keymaps in `lua/mappings.lua` and existing LSP/Conform/Treesitter/Copilot/Ipynb functionality.
- Every task must pass headless Neovim verification (`nvim --headless`) with zero Lua errors.

---

### Task 1: Core Theme, Chadrc, Options & Dead-File Cleanup

**Files:**
- Modify: `init.lua:28-38`
- Modify: `lua/chadrc.lua:1-19`
- Modify: `lua/options.lua:1-9`
- Modify: `lua/configs/tokyonight.lua:1-4`
- Delete: `lua/configs/pywal.lua`, `lua/themes/pywal.lua`, `lua/configs/nightfox.lua`

- [ ] **Step 1: Delete conflicting theme/watcher files (`pywal` and `nightfox`)**

```bash
rm -f lua/configs/pywal.lua lua/themes/pywal.lua lua/configs/nightfox.lua
```

- [ ] **Step 2: Update `init.lua` to remove base46 statusline cache and pywal loader**

```lua
vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " "

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require "configs.lazy"

-- load plugins
require("lazy").setup({
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  { import = "plugins" },
}, lazy_config)

-- load theme
dofile(vim.g.base46_cache .. "defaults")

require "options"
require "autocmds"

vim.schedule(function()
  require "mappings"
end)
```

- [ ] **Step 3: Update `lua/chadrc.lua` to use solid `tokyonight` and disable NvChad bars**

```lua
---@type ChadrcConfig
local M = {}

M.base46 = {
  theme = "tokyonight",
  transparency = false,
}

M.ui = {
  tabufline = {
    enabled = false,
  },
  statusline = {
    enabled = false,
  },
}

return M
```

- [ ] **Step 4: Update `lua/options.lua` with clean coding & ricing defaults**

```lua
require "nvchad.options"

vim.wo.relativenumber = true
vim.wo.signcolumn = "yes"
vim.opt.termguicolors = true
vim.o.wrap = false
vim.opt.tabstop = 2
vim.opt.updatetime = 300

vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.pumheight = 10
vim.opt.laststatus = 3
vim.opt.cmdheight = 0
vim.opt.fillchars = { eob = " " }
```

- [ ] **Step 5: Update `lua/configs/tokyonight.lua` with solid `night` config and subtle borders**

```lua
return {
  style = "night",
  transparent = false,
  styles = {
    comments = { italic = true },
    keywords = { italic = true },
    sidebars = "dark",
    floats = "dark",
  },
  on_highlights = function(hl, c)
    hl.WinSeparator = { fg = c.bg_highlight }
    hl.FloatBorder = { fg = c.bg_highlight, bg = c.bg_dark }
    hl.TelescopeBorder = { fg = c.bg_highlight, bg = c.bg_dark }
    hl.TelescopePromptBorder = { fg = c.bg_highlight, bg = c.bg_dark }
    hl.CursorLineNr = { fg = c.blue, bold = true }
  end,
}
```

- [ ] **Step 6: Verify headless startup & options**

Run: `nvim --headless -c 'assert(vim.g.colors_name == "tokyonight-night" or vim.g.colors_name == "tokyonight")' -c 'assert(vim.o.laststatus == 3)' -c 'assert(vim.o.cmdheight == 0)' -c 'assert(vim.o.lazyredraw == false)' +qa`
Expected: Exit code 0 with no Lua errors.

- [ ] **Step 7: Commit core theme and options cleanup**

```bash
git add init.lua lua/chadrc.lua lua/options.lua lua/configs/tokyonight.lua
git add -u lua/configs/pywal.lua lua/themes/pywal.lua lua/configs/nightfox.lua
git commit -m "refactor: unify solid tokyonight theme, clean options, remove pywal/nightfox"
```

---

### Task 2: Flat Minimal Lualine Statusline

**Files:**
- Modify: `lua/configs/lualine.lua:1-29`

- [ ] **Step 1: Replace powerline lualine config with flat Tokyo Night layout**

```lua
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
```

- [ ] **Step 2: Verify lualine loads cleanly in headless Neovim**

Run: `nvim --headless -c 'lua require("configs.lualine")' +qa`
Expected: Exit code 0 with no errors.

- [ ] **Step 3: Commit lualine redesign**

```bash
git add lua/configs/lualine.lua
git commit -m "style(lualine): use flat minimal tokyonight statusline"
```

---

### Task 3: Minimal Bufferline, Neo-tree, Telescope & Indent Guides

**Files:**
- Modify: `lua/configs/bufferline.lua:1-9`
- Modify: `lua/configs/neotree.lua:1-98`
- Modify: `lua/configs/telescope.lua:1-19`
- Modify: `lua/configs/indent_blankline.lua:1-64`

- [ ] **Step 1: Update `lua/configs/bufferline.lua` with clean thin style and neo-tree offset**

```lua
require("bufferline").setup {
  options = {
    numbers = "none",
    close_command = "bdelete! %d",
    right_mouse_command = "bdelete! %d",
    always_show_bufferline = false,
    show_buffer_close_icons = false,
    show_close_icon = false,
    separator_style = "thin",
    diagnostics = "nvim_lsp",
    diagnostics_indicator = function(count, level)
      local icon = level:match "error" and " " or " "
      return " " .. icon .. count
    end,
    offsets = {
      {
        filetype = "neo-tree",
        text = "Explorer",
        highlight = "Directory",
        separator = true,
      },
    },
  },
}
```

- [ ] **Step 2: Simplify `lua/configs/neotree.lua` highlights & set width to 30**

Update `apply_highlights()` and `window.width` in `lua/configs/neotree.lua` (preserving `git_symbols`, `renderers`, `filesystem`, and `document_symbols`):

```lua
local function apply_highlights()
  local set = vim.api.nvim_set_hl
  set(0, "NeoTreeNormal", { link = "NormalSB" })
  set(0, "NeoTreeNormalNC", { link = "NormalSB" })
  set(0, "NeoTreeWinSeparator", { link = "WinSeparator" })
  set(0, "NeoTreeEndOfBuffer", { link = "EndOfBuffer" })
  set(0, "NeoTreeDirectoryIcon", { fg = "#7aa2f7" })
  set(0, "NeoTreeDirectoryName", { fg = "#c0caf5", bold = true })
  set(0, "NeoTreeFileNameOpened", { fg = "#7aa2f7", bold = true })
  set(0, "NeoTreeRootName", { fg = "#7aa2f7", bold = true })
  set(0, "NeoTreeModified", { fg = "#e0af68" })
end

apply_highlights()

local theme_group = vim.api.nvim_create_augroup("NeoTreeTheme", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", {
  group = theme_group,
  callback = apply_highlights,
})
```

And change `window.width = 34` to `window.width = 30`.

- [ ] **Step 3: Update `lua/configs/telescope.lua` to prompt-on-top ascending layout**

```lua
require("telescope").setup {
  defaults = {
    layout_strategy = "horizontal",
    layout_config = {
      prompt_position = "top",
      preview_width = 0.55,
    },
    sorting_strategy = "ascending",
    winblend = 0,
  },
  pickers = {
    find_files = {
      previewer = true,
      hidden = false,
    },
    live_grep = {},
    buffers = {
      sort_lastused = false,
    },
    help_tags = {},
  },
}
```

- [ ] **Step 4: Replace rainbow `lua/configs/indent_blankline.lua` with subtle Tokyo Night guides**

```lua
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
```

- [ ] **Step 5: Verify Neo-tree, Telescope, and Indent Blankline configs load cleanly**

Run: `nvim --headless -c 'lua require("configs.telescope")' -c 'lua require("configs.indent_blankline")' -c 'lua require("configs.neotree")' +qa`
Expected: Exit code 0 with no Lua errors.

- [ ] **Step 6: Commit UI component configs**

```bash
git add lua/configs/bufferline.lua lua/configs/neotree.lua lua/configs/telescope.lua lua/configs/indent_blankline.lua
git commit -m "style: polish bufferline, neo-tree, telescope, and subtle indent guides"
```

---

### Task 4: Floating Cmdline & Notifications (`noice.nvim` + `nvim-notify`) and Plugin Cleanup

**Files:**
- Create: `lua/configs/noice.lua`
- Modify: `lua/plugins/init.lua:1-205`

- [ ] **Step 1: Create `lua/configs/noice.lua`**

```lua
require("notify").setup {
  background_colour = "#1a1b26",
  render = "minimal",
  stages = "fade",
  timeout = 2500,
}

require("noice").setup {
  lsp = {
    override = {
      ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
      ["vim.lsp.util.stylize_markdown"] = true,
      ["cmp.entry.get_documentation"] = true,
    },
  },
  presets = {
    bottom_search = true,
    command_palette = true,
    long_message_to_split = true,
    lsp_doc_border = true,
  },
  routes = {
    {
      filter = {
        event = "msg_show",
        any = {
          { find = "%d+L, %d+B" },
          { find = "; after #%d+" },
          { find = "; before #%d+" },
        },
      },
      view = "mini",
    },
  },
}
```

- [ ] **Step 2: Update `lua/plugins/init.lua` (remove conflicts, disable `nvim-tree`, enable `bufferline`, add `noice`, tune `smear-cursor`)**

Edit `lua/plugins/init.lua` to:
1. Add `{ "nvim-tree/nvim-tree.lua", enabled = false }` to disable NvChad's built-in file tree.
2. Uncomment and enable `akinsho/bufferline.nvim` (`event = "VeryLazy"`, `config = function() require "configs.bufferline" end`).
3. Remove `EdenEast/nightfox.nvim`, `josstei/whisk.nvim`, and `TheGLander/indent-rainbowline.nvim`.
4. Add `folke/noice.nvim`:
```lua
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
      "rcarriga/nvim-notify",
    },
    config = function()
      require "configs.noice"
    end,
  },
```
5. Update `sphamba/smear-cursor.nvim` opts:
```lua
  {
    "sphamba/smear-cursor.nvim",
    opts = {
      stiffness = 0.8,
      trailing_stiffness = 0.5,
      distance_stop_animating = 0.5,
      smear_between_buffers = true,
      smear_between_neighbor_lines = true,
      scroll_buffer_space = true,
      legacy_computing_symbols_support = false,
      smear_insert_mode = true,
    },
  },
```

- [ ] **Step 3: Sync plugins with Lazy and verify headless startup**

Run: `nvim --headless "+Lazy! sync" +qa && nvim --headless "+Lazy! check" +qa`
Expected: New plugins (`noice.nvim`, `nvim-notify`, `bufferline.nvim`) install/enable cleanly, removed plugins clean up, zero Lua errors.

- [ ] **Step 4: Commit plugin list and noice config**

```bash
git add lua/configs/noice.lua lua/plugins/init.lua lazy-lock.json
git commit -m "feat: add noice floating cmdline, enable bufferline, remove conflicting plugins"
```

---

### Task 5: End-to-End Verification

- [ ] **Step 1: Verify clean headless startup and active colorscheme/options/plugins**

Run:
```bash
nvim --headless \
  -c 'lua assert(vim.g.colors_name:match("tokyonight"), "Expected tokyonight colorscheme")' \
  -c 'lua assert(vim.o.laststatus == 3, "Expected global statusline")' \
  -c 'lua assert(vim.o.cmdheight == 0, "Expected cmdheight 0")' \
  -c 'lua assert(package.loaded["lualine"] ~= nil or pcall(require, "lualine"))' \
  -c 'lua assert(pcall(require, "noice"))' \
  -c 'lua assert(pcall(require, "bufferline"))' \
  +qa
```
Expected: Exit code 0, zero errors or warnings.

- [ ] **Step 2: Smoke-test interactive visual launch**

Open `nvim` in a terminal to confirm:
- Solid `#1a1b26` Tokyo Night background, no `~` on empty lines.
- Flat `lualine` at the bottom, no NvChad statusline.
- `bufferline` hidden for 1 buffer, appears cleanly when opening a second file (`:e README.md`).
- `<leader>e` opens `neo-tree` cleanly aligned with `bufferline`.
- `<leader>ff` opens `telescope` with prompt at top.
- `:` opens `noice` floating cmdline at top center.
