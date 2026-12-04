# Neovim Tokyo Night Clean & Riced Redesign

**Date:** 2026-12-04
**Status:** Approved for Spec Review
**Base Framework:** NvChad v2.5 (`lua/chadrc.lua`, `lazy.nvim`)

## 1. Goal & Design Principles

Redesign the existing Neovim configuration to feel **simple, clean, cohesive, and riced** for daily coding on a **solid Tokyo Night** (`night`) base.

Key principles:
- **Single Source of Truth:** `folke/tokyonight.nvim` (`style = "night"`, `transparent = false`) owns the colorscheme and plugin highlights.
- **No Overlapping UI Layers:** Remove conflicting statuslines, theme watchers, file trees, and animation plugins.
- **Low Visual Noise:** Replace sharp powerline triangles, rainbow indent blocks, and empty-buffer `~` markers with flat, subtle, high-contrast elements.
- **Preserve Existing Workflow:** Keep existing user keymaps (`lua/mappings.lua`), LSP/Conform/Treesitter/Copilot/Ipynb setups intact unless directly related to UI conflicts.

---

## 2. Core Architecture & Cleanup

### 2.1 Theme & Base46 Alignment
- **`lua/configs/tokyonight.lua`**:
  - `style = "night"`, `transparent = false` (`#1a1b26` main background, `#16161e` sidebars/floats).
  - `styles`: `comments = { italic = true }`, `keywords = { italic = true }`, `sidebars = "dark"`, `floats = "dark"`.
  - `on_highlights`:
    - `WinSeparator`: thin subtle border (`#292e42`).
    - `FloatBorder` & `TelescopeBorder`: clean border matching `#292e42` on `#16161e`.
    - `CursorLine`: subtle highlight (`#292e42` or Tokyo Night default).
    - `CursorLineNr`: bold `#7aa2f7`.
- **`lua/chadrc.lua`**:
  - Set `M.base46.theme = "tokyonight"` and `M.base46.transparency = false`.
  - Disable NvChad UI bars: `M.ui.tabufline.enabled = false` and `M.ui.statusline.enabled = false`.
- **`init.lua`**:
  - Remove `dofile(vim.g.base46_cache .. "statusline")` since `lualine.nvim` replaces it.
  - Remove `require "configs.pywal"` from `vim.schedule`.

### 2.2 Conflict & Dead-Code Removal
- Delete `lua/configs/pywal.lua` and `lua/themes/pywal.lua` (removes 2-second polling timer and pywal overrides).
- Delete `lua/configs/nightfox.lua` and remove `EdenEast/nightfox.nvim` from `lua/plugins/init.lua`.
- Remove `josstei/whisk.nvim` from `lua/plugins/init.lua` (avoids cursor/scroll animation conflict with `smear-cursor.nvim`).
- Remove `TheGLander/indent-rainbowline.nvim` dependency from `indent-blankline.nvim`.
- Explicitly disable NvChad's built-in `nvim-tree/nvim-tree.lua` (`enabled = false`) in `lua/plugins/init.lua` so `nvim-neo-tree/neo-tree.nvim` is the sole file explorer.

### 2.3 Editor Options (`lua/options.lua`)
- Keep `relativenumber = true`, `termguicolors = true`, `wrap = false`, `tabstop = 2`, `updatetime = 300`.
- Remove `lazyredraw = true` (conflicts with `noice.nvim` and `smear-cursor.nvim`).
- Add clean coding/ricing defaults:
  - `vim.opt.cursorline = true`
  - `vim.wo.signcolumn = "yes"` (prevents horizontal jitter when LSP diagnostics appear)
  - `vim.opt.scrolloff = 8` and `vim.opt.sidescrolloff = 8`
  - `vim.opt.pumheight = 10`
  - `vim.opt.laststatus = 3` (global statusline)
  - `vim.opt.cmdheight = 0` (pairs cleanly with `noice.nvim` floating cmdline)
  - `vim.opt.fillchars = { eob = " " }` (hides `~` on empty lines)

---

## 3. UI Components & Ricing

### 3.1 Statusline (`lua/configs/lualine.lua`)
- Use `theme = "tokyonight"` (auto-synced with `folke/tokyonight.nvim`) and `globalstatus = true`.
- Flat, separator-free aesthetic:
  - `component_separators = { left = "", right = "" }`
  - `section_separators = { left = "", right = "" }`
- Layout:
  - `lualine_a`: compact `mode` indicator (e.g., 1-letter or short icon+label).
  - `lualine_b`: `branch`, `diff` (minimal `+`/`~`/`-` symbols).
  - `lualine_c`: `filename` (`path = 1`, modified `●`, readonly `󰌾`).
  - `lualine_x`: `diagnostics` (error/warn/info/hint), active LSP client name, `filetype` (icon only or compact).
  - `lualine_y`: `progress`.
  - `lualine_z`: `location` (`%l:%c`).

### 3.2 Top Buffer Bar (`akinsho/bufferline.nvim` + `lua/configs/bufferline.lua`)
- Re-enable `akinsho/bufferline.nvim` in `lua/plugins/init.lua` (`event = "VeryLazy"`).
- Configuration:
  - `always_show_bufferline = false` (only visible when >1 buffer is open).
  - `separator_style = "thin"`, `show_buffer_close_icons = false`, `show_close_icon = false`.
  - `diagnostics = "nvim_lsp"` with compact error/warn indicator.
  - `offsets`: `{ { filetype = "neo-tree", text = "Explorer", highlight = "Directory", separator = true } }`.

### 3.3 File Explorer (`lua/configs/neotree.lua`)
- Keep existing git symbols, document symbols, and renderer layout.
- Simplify highlight logic to rely cleanly on `tokyonight.nvim` groups (`NormalSB` / `NeoTreeNormal`, subtle `NeoTreeWinSeparator`).
- Set `window.width = 30` for more horizontal coding space.

### 3.4 Fuzzy Finder (`lua/configs/telescope.lua`)
- Modern prompt-on-top layout:
  - `layout_strategy = "horizontal"`
  - `layout_config = { prompt_position = "top", preview_width = 0.55 }`
  - `sorting_strategy = "ascending"`
  - `winblend = 0`

### 3.5 Indent Guides (`lua/configs/indent_blankline.lua`)
- Replace `indent-rainbowline.nvim` with clean `ibl` setup:
  - `indent = { char = "│", highlight = "IblIndent" }` (`#292e42`, subtle).
  - `scope = { enabled = true, char = "│", highlight = "IblScope", show_start = false, show_end = false }` (`#7aa2f7` subtle scope line).
  - Exclude helper filetypes (`help`, `lazy`, `mason`, `neo-tree`, `notify`, `noice`).

### 3.6 Floating Cmdline & Notifications (`folke/noice.nvim`)
- Add `folke/noice.nvim` (`event = "VeryLazy"`) with dependencies `MunifTanjim/nui.nvim` and `rcarriga/nvim-notify` (configured with solid Tokyo Night `background_colour = "#1a1b26"` and compact `render = "minimal"`).
- Noice config:
  - `lsp.override`: `cmp.entry.get_documentation`, `vim.lsp.util.convert_input_to_markdown_lines`, `vim.lsp.util.stylize_markdown` set to `true`.
  - `presets`: `bottom_search = true`, `command_palette = true`, `long_message_to_split = true`, `lsp_doc_border = true`.
  - Route noisy `"written"` / search-count messages to `mini` view.

### 3.7 Cursor Animation (`sphamba/smear-cursor.nvim`)
- Keep `sphamba/smear-cursor.nvim` as the sole cursor motion plugin, tuned for snappy coding:
  - `stiffness = 0.8`
  - `trailing_stiffness = 0.5`
  - `distance_stop_animating = 0.5`
  - `smear_between_buffers = true`
  - `smear_between_neighbor_lines = true`
  - `scroll_buffer_space = true`
  - `smear_insert_mode = true`

---

## 4. Verification Criteria
1. `nvim --headless "+Lazy! check" +qa` or clean startup produces zero Lua errors or plugin conflicts.
2. Colorscheme resolves to `tokyonight-night` with solid `#1a1b26` background and no pywal timer running.
3. Opening Neovim shows:
   - Flat `lualine` statusline at bottom (`laststatus = 3`), no NvChad statusline.
   - `bufferline` hidden for single buffer, appears cleanly when >=2 buffers are open, aligned with `neo-tree`.
   - Thin subtle indent guides (`│`) without rainbow background blocks.
   - Floating `noice` cmdline on `:` / `;`, clean minimal notifications, and snappy `smear-cursor`.
