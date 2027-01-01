-- ============================================================================
-- Feature: Treesitter Syntax Highlighting (lua/plugins/treesitter.lua)
-- ============================================================================
-- Gives accurate AST-based code colors and indentation instead of basic regex.
-- Built for Neovim 0.12 / 0.13+.
--
-- SWITCH PROVIDER HERE:
--   "nvim-treesitter" -> (Active) Full language parser manager + native highlighter
--   "native"          -> Zero-plugin mode using only Neovim 0.13's bundled parsers
--                        (c, lua, markdown, diff, vim, vimdoc, query)
-- ============================================================================
local ACTIVE_TREESITTER = "nvim-treesitter"

-- Add any languages you work with here (compiled automatically when `tree-sitter`
-- CLI is installed via `brew install tree-sitter-cli` or `:MasonInstall tree-sitter-cli`)
local LANGUAGES = {
  "bash",
  "c",
  "cpp",
  "css",
  "html",
  "javascript",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "sql",
  "toml",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}

-- Start Neovim's native Treesitter highlighting whenever a parser is available
local function enable_native_treesitter()
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("UserTreesitterStart", { clear = true }),
    callback = function(ev)
      -- pcall safely skips filetypes that don't have a parser installed yet
      pcall(vim.treesitter.start, ev.buf)
    end,
  })
end

local providers = {
  -- 1. Full parser manager (main branch required for Neovim 0.12 / 0.13+)
  ["nvim-treesitter"] = {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      enable_native_treesitter()

      -- Only trigger automatic compilation if `tree-sitter` CLI is on PATH,
      -- so fresh machines never show startup errors before installing it.
      if vim.fn.executable("tree-sitter") == 1 then
        require("nvim-treesitter").install(LANGUAGES)
      end
    end,
  },

  -- 2. Zero-plugin fallback (uses Neovim 0.13's built-in parsers only)
  ["native"] = {
    dir = vim.fn.stdpath("config"),
    name = "native-treesitter",
    lazy = false,
    config = function()
      enable_native_treesitter()
    end,
  },
}

local selected = assert(
  providers[ACTIVE_TREESITTER],
  "Unknown ACTIVE_TREESITTER in treesitter.lua: " .. tostring(ACTIVE_TREESITTER)
)
return selected
