return {
  -- Conform: Lightweight code formatter (auto-format on save / call)
  {
    "stevearc/conform.nvim",
    opts = require "configs.conform",
  },

  -- LSPConfig: Quickstart configurations for Neovim LSP
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- Treesitter: Advanced syntax highlighting and AST-based code parsing
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    event = "BufRead",
    build = ":TSUpdate",
    opts = require "configs.treesitter",
  },

  -- Diffview: Single and multi-tab diff and merge tool for Git
  {
    "sindrets/diffview.nvim",
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewToggleFiles",
      "DiffviewFocusFiles",
      "DiffviewFileHistory",
    },
  },

  -- Tokyo Night: Clean, aesthetic dark theme celebrating downtown Tokyo
  {
    "folke/tokyonight.nvim",
    name = "tokyo-night",
    lazy = false,
    priority = 1000,
    opts = require "configs.tokyonight",
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd.colorscheme "tokyonight"
    end,
  },

  -- Cord: Discord Rich Presence plugin with deep Neovim integration
  {
    "vyfor/cord.nvim",
    build = "noop",
    event = "VeryLazy",
    config = function()
      require "configs.cord"
    end,
  },

  -- Neo-tree: File explorer and project management sidebar
  {
    "nvim-neo-tree/neo-tree.nvim",
    cmd = "Neotree",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    config = function()
      require "configs.neotree"
    end,
  },

  -- GitHub Copilot: Official GitHub Copilot inline AI completions
  {
    "github/copilot.vim",
    cmd = "Copilot",
  },

  -- CopilotChat: Interactive chat interface for GitHub Copilot
  {
    "CopilotC-Nvim/CopilotChat.nvim",
    dependencies = {
      { "nvim-lua/plenary.nvim", branch = "master" },
    },
    branch = "canary",
    build = "make tiktoken",
    opts = {
      -- See Configuration section for options
    },
  },

  -- Telescope: Highly extensible fuzzy finder over lists, files, and git
  {
    "nvim-telescope/telescope.nvim",
    branch = "master",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require "configs.telescope"
    end,
  },

  -- Disable NvChad's built-in nvim-tree in favor of neo-tree
  {
    "nvim-tree/nvim-tree.lua",
    enabled = false,
  },

  -- Lualine: Blazing fast and easy to configure statusline
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require "configs.lualine"
    end,
    event = "VeryLazy",
  },

  -- Mason: Portable package manager for LSP servers, DAP, linters & formatters
  {
    "williamboman/mason.nvim",
    opts = require "configs.mason",
  },

  -- Vim Blade: Laravel Blade syntax highlighting support
  {
    "jwalton512/vim-blade",
    ft = "blade",
  },

  -- Ipynb: Jupyter Notebook (.ipynb) renderer and integration
  {
    "ajbucci/ipynb.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "neovim/nvim-lspconfig",
    },
    opts = require "configs.ipynb_nvim",
  },

  -- Indent Blankline: Subtle Tokyo Night indent guides
  {
    "lukas-reineke/indent-blankline.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require "configs.indent_blankline"
    end,
  },

  -- Noice: Floating cmdline, clean UI messages, and notifications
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

  -- Render Markdown: Plugin to improve viewing Markdown files directly in Neovim
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = { "markdown" },
    opts = require "configs.render_markdown",
  },

  -- Smear Cursor: Smooth animated smear/motion trail on cursor movement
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
}
