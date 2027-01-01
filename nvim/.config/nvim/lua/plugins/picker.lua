-- ============================================================================
-- Feature: Fuzzy Finder / Project Search (lua/plugins/picker.lua)
-- ============================================================================
-- Jump to files, search text across your project (via ripgrep), switch buffers,
-- and search help or keymaps.
--
-- SWITCH PROVIDER HERE (all 3 share the exact same <Space>f... shortcuts!):
--   "fzf-lua"   -> (Active) Blazing fast; reuses your installed `fzf`, `rg`, `fd`
--   "telescope" -> Classic, widely used pure-Lua Neovim fuzzy finder
--   "snacks"    -> Modern lightweight picker from folke/snacks.nvim
-- ============================================================================
local ACTIVE_PICKER = "fzf-lua"

-- Shared shortcuts across ALL providers:
--   <Space>ff : Find files in current project
--   <Space>fw : Find word (live grep across project)
--   <Space>fb : Find open buffers
--   <Space>fr : Find recently opened files
--   <Space>fh : Search Neovim help docs
--   <Space>fk : Search all keyboard shortcuts

local providers = {
  -- 1. fzf-lua (Fastest; uses your Homebrew `fzf` binary)
  ["fzf-lua"] = {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    keys = {
      { "<leader>ff", "<cmd>FzfLua files<CR>", desc = "Find files" },
      { "<leader>fw", "<cmd>FzfLua live_grep<CR>", desc = "Find word (live grep)" },
      { "<leader>fb", "<cmd>FzfLua buffers<CR>", desc = "Find open buffers" },
      { "<leader>fr", "<cmd>FzfLua oldfiles<CR>", desc = "Find recent files" },
      { "<leader>fh", "<cmd>FzfLua helptags<CR>", desc = "Find help tags" },
      { "<leader>fk", "<cmd>FzfLua keymaps<CR>", desc = "Find keymaps" },
    },
    opts = {
      winopts = {
        height = 0.85,
        width = 0.85,
        border = "rounded",
      },
    },
  },

  -- 2. Telescope (Classic ecosystem standard)
  ["telescope"] = {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
      { "<leader>fw", "<cmd>Telescope live_grep<CR>", desc = "Find word (live grep)" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Find open buffers" },
      { "<leader>fr", "<cmd>Telescope oldfiles<CR>", desc = "Find recent files" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Find help tags" },
      { "<leader>fk", "<cmd>Telescope keymaps<CR>", desc = "Find keymaps" },
    },
    opts = {
      defaults = {
        sorting_strategy = "ascending",
        layout_config = { prompt_position = "top" },
      },
    },
  },

  -- 3. Snacks Picker (Clean modern alternative)
  ["snacks"] = {
    "folke/snacks.nvim",
    keys = {
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
      { "<leader>fw", function() Snacks.picker.grep() end, desc = "Find word (live grep)" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Find open buffers" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Find recent files" },
      { "<leader>fh", function() Snacks.picker.help() end, desc = "Find help tags" },
      { "<leader>fk", function() Snacks.picker.keymaps() end, desc = "Find keymaps" },
    },
    opts = {
      picker = { enabled = true },
    },
  },
}

local selected = assert(
  providers[ACTIVE_PICKER],
  "Unknown ACTIVE_PICKER in picker.lua: " .. tostring(ACTIVE_PICKER)
)
return selected
