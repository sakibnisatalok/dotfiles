-- ============================================================================
-- Neovim Entrypoint (init.lua)
-- ============================================================================
-- Load order matters:
--   1. Leader key & editor options (must load BEFORE plugins)
--   2. Core keymaps (save, quit, window navigation, Rex CLI splits)
--   3. lazy.nvim plugin manager (auto-loads every file in lua/plugins/*.lua)
-- ============================================================================

-- 1. Core editor settings (lua/config/options.lua)
require("config.options")

-- 2. Core keyboard shortcuts (lua/config/keymaps.lua)
require("config.keymaps")

-- 3. Bootstrap lazy.nvim automatically on any new machine (macOS or Ubuntu)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
    }, true, {})
  end
end
vim.opt.rtp:prepend(lazypath)

-- 4. Load all modular feature files inside lua/plugins/*.lua
require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  install = {
    colorscheme = { "gruvbox-material", "habamax" },
  },
  checker = {
    enabled = false, -- Don't nag about plugin updates on startup (run :Lazy sync manually)
  },
  change_detection = {
    notify = false, -- Reload config quietly when you edit files
  },
  ui = {
    border = "rounded",
  },
})
