-- ============================================================================
-- Feature: File Explorer (lua/plugins/explorer.lua)
-- ============================================================================
-- Browse, create, rename, and delete files & folders.
--
-- SWITCH PROVIDER HERE (all 3 share the exact same <Space>e / <Space>E keys!):
--   "yazi"     -> (Active) Opens your installed `yazi` TUI in a floating popup
--   "oil"      -> Edit directories like a normal Vim buffer (rename = edit text!)
--   "neo-tree" -> Traditional IDE / Zed-style docked left sidebar tree
-- ============================================================================
local ACTIVE_EXPLORER = "yazi"

-- Shared shortcuts across ALL providers:
--   <Space>e : Open / toggle explorer at the current file's folder
--   <Space>E : Open explorer at the project root directory

-- Disable Vim's old built-in netrw browser so chosen explorer takes over cleanly
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local providers = {
  -- 1. Yazi (Reuses the `yazi` CLI tool already in your dotfiles/Brewfile!)
  ["yazi"] = {
    "mikavilpas/yazi.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>e", "<cmd>Yazi<CR>", desc = "Explorer: Open Yazi at current file" },
      { "<leader>E", "<cmd>Yazi cwd<CR>", desc = "Explorer: Open Yazi at project root" },
    },
    opts = {
      open_for_directories = true, -- `nvim .` opens Yazi automatically
      floating_window_scaling_factor = 0.85,
    },
  },

  -- 2. Oil.nvim (Buffer-style explorer: press `-` or `<Space>e`, edit filenames, `:w`!)
  ["oil"] = {
    "stevearc/oil.nvim",
    lazy = false,
    keys = {
      { "<leader>e", "<cmd>Oil --float<CR>", desc = "Explorer: Open Oil at current file" },
      { "<leader>E", function() require("oil").open_float(vim.fn.getcwd()) end, desc = "Explorer: Open Oil at project root" },
      { "-", "<cmd>Oil<CR>", desc = "Open parent directory in Oil" },
    },
    opts = {
      default_file_explorer = true,
      view_options = { show_hidden = true },
      float = { padding = 3, max_width = 90, max_height = 30, border = "rounded" },
    },
  },

  -- 3. Neo-tree (Classic Zed / VS Code docked left sidebar)
  ["neo-tree"] = {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
    },
    cmd = "Neotree",
    keys = {
      { "<leader>e", "<cmd>Neotree toggle reveal<CR>", desc = "Explorer: Toggle sidebar at current file" },
      { "<leader>E", "<cmd>Neotree toggle dir=./<CR>", desc = "Explorer: Toggle sidebar at project root" },
    },
    opts = {
      filesystem = {
        filtered_items = { hide_dotfiles = false },
        follow_current_file = { enabled = true },
      },
      window = { width = 32 },
    },
  },
}

local selected = assert(
  providers[ACTIVE_EXPLORER],
  "Unknown ACTIVE_EXPLORER in explorer.lua: " .. tostring(ACTIVE_EXPLORER)
)
return selected
