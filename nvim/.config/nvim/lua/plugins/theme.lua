-- ============================================================================
-- Feature: Theme, Statusline & Shortcut Guide (lua/plugins/theme.lua)
-- ============================================================================
-- SWITCH THEME PROVIDER HERE (change this 1 line and restart Neovim):
--   "zed-gruvbox-ish" -> (Active) Matches your Zed "Gruvbox ish Dark Hard" (#1d2021)
--   "gruvbox"         -> Classic Gruvbox Dark Hard
--   "kanagawa"        -> Matches your Ghostty Kanagawa Wave palette (#1f1f28)
--   "ayu-light"       -> Matches your Zed light theme ("Ayu Light")
-- ============================================================================
local ACTIVE_THEME = "zed-gruvbox-ish"

-- Optional UI helpers (set to false anytime if you want an even sparser screen)
local ENABLE_STATUSLINE = true  -- Clean bottom bar showing mode, git branch, file
local ENABLE_WHICH_KEY  = true  -- Popup guide when you press <Space> and pause
local TRANSPARENT_BG    = false -- Set true to let Rex / Ghostty background show through
local ENABLE_ITALICS    = false -- false = keep ALL syntax & comments upright/normal (no italics)

-- Strip italic styling from every highlight group (works across ALL themes & Treesitter)
if not ENABLE_ITALICS then
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("UserDisableItalics", { clear = true }),
    callback = function()
      for name, val in pairs(vim.api.nvim_get_hl(0, {})) do
        if val.italic or (val.cterm and val.cterm.italic) then
          val.italic = false
          if val.cterm then
            val.cterm.italic = false
          end
          vim.api.nvim_set_hl(0, name, val)
        end
      end
    end,
  })
end

-- ----------------------------------------------------------------------------
-- Theme Providers
-- ----------------------------------------------------------------------------
local themes = {
  -- 1. Exact match for your Zed "Gruvbox ish Dark Hard" palette
  ["zed-gruvbox-ish"] = {
    "sainnhe/gruvbox-material",
    lazy = false,
    priority = 1000, -- Load theme before all other UI plugins
    config = function()
      vim.o.background = "dark"
      vim.g.gruvbox_material_background = "hard" -- #1d2021
      vim.g.gruvbox_material_foreground = "mix"  -- #dfbf8e
      vim.g.gruvbox_material_enable_italic = ENABLE_ITALICS and 1 or 0
      vim.g.gruvbox_material_disable_italic_comment = ENABLE_ITALICS and 0 or 1
      vim.g.gruvbox_material_better_performance = 1
      vim.g.gruvbox_material_transparent_background = TRANSPARENT_BG and 1 or 0

      -- Fine-tune highlights to mirror Zed's "Gruvbox ish Dark Hard" hex colors
      vim.api.nvim_create_autocmd("ColorScheme", {
        pattern = "gruvbox-material",
        callback = function()
          local hl = vim.api.nvim_set_hl
          if not TRANSPARENT_BG then
            hl(0, "Normal", { fg = "#dfbf8e", bg = "#1d2021" })
            hl(0, "NormalFloat", { fg = "#dfbf8e", bg = "#1d2021" })
            hl(0, "SignColumn", { bg = "#1d2021" })
          end
          hl(0, "FloatBorder", { fg = "#3c3836", bg = TRANSPARENT_BG and "NONE" or "#1d2021" })
          hl(0, "WinSeparator", { fg = "#282828" })
          hl(0, "CursorLine", { bg = "#282828" })
          hl(0, "LineNr", { fg = "#3c3836" })
          hl(0, "CursorLineNr", { fg = "#dfbf8e", bold = true })
          hl(0, "Comment", { fg = "#928374", italic = ENABLE_ITALICS })
          hl(0, "String", { fg = "#8b9553" })
          hl(0, "Function", { fg = "#87af87" })
          hl(0, "Keyword", { fg = "#d75f5f" })
          hl(0, "Type", { fg = "#d69617" })
          hl(0, "Constant", { fg = "#d3869b" })
          hl(0, "Number", { fg = "#d3869b" })
        end,
      })

      vim.cmd.colorscheme("gruvbox-material")
    end,
  },

  -- 2. Classic Gruvbox Dark Hard
  ["gruvbox"] = {
    "ellisonleao/gruvbox.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.o.background = "dark"
      require("gruvbox").setup({
        contrast = "hard",
        transparent_mode = TRANSPARENT_BG,
        italic = {
          strings = ENABLE_ITALICS,
          emphasis = ENABLE_ITALICS,
          comments = ENABLE_ITALICS,
          operators = ENABLE_ITALICS,
          folds = ENABLE_ITALICS,
        },
      })
      vim.cmd.colorscheme("gruvbox")
    end,
  },

  -- 3. Kanagawa Wave (matches your Ghostty config colors)
  ["kanagawa"] = {
    "rebelot/kanagawa.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("kanagawa").setup({
        theme = "wave",
        transparent = TRANSPARENT_BG,
        commentStyle = { italic = ENABLE_ITALICS },
        keywordStyle = { italic = ENABLE_ITALICS },
      })
      vim.cmd.colorscheme("kanagawa")
    end,
  },

  -- 4. Ayu Light (matches your Zed light mode theme)
  ["ayu-light"] = {
    "Shatur/neovim-ayu",
    lazy = false,
    priority = 1000,
    config = function()
      vim.o.background = "light"
      require("ayu").setup({ mirage = false })
      vim.cmd.colorscheme("ayu-light")
    end,
  },
}

local selected_theme = assert(themes[ACTIVE_THEME], "Unknown ACTIVE_THEME in theme.lua: " .. tostring(ACTIVE_THEME))

return {
  selected_theme,

  -- Minimal bottom status bar (matches Zed's clean status bar without clutter)
  {
    "nvim-lualine/lualine.nvim",
    enabled = ENABLE_STATUSLINE,
    event = "VeryLazy",
    opts = {
      options = {
        theme = "auto",
        globalstatus = true, -- Single clean bar across all splits
        component_separators = { left = "│", right = "│" },
        section_separators = { left = "", right = "" },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff" },
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "diagnostics", "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },

  -- Beginner-friendly keybind popup: press <Space> and wait 400ms to see keys!
  {
    "folke/which-key.nvim",
    enabled = ENABLE_WHICH_KEY,
    event = "VeryLazy",
    opts = {
      preset = "helix", -- Compact bottom-right popup (doesn't cover your code)
      icons = { mappings = false }, -- Clean text labels without noisy icon clutter
      spec = {
        { "<leader>f", group = "Find / Search" },
        { "<leader>g", group = "Git" },
        { "<leader>r", group = "Rex / Refactor" },
        { "<leader>s", group = "Splits" },
        { "<leader>b", group = "Buffers" },
      },
    },
  },
}
