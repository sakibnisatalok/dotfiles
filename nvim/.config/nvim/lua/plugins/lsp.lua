-- ============================================================================
-- Feature: LSP Code Intelligence & Formatting (lua/plugins/lsp.lua)
-- ============================================================================
-- Powers go-to-definition, hover docs, inline error diagnostics, symbol rename,
-- and code formatting using Neovim 0.13's native `vim.lsp.config` / `enable`.
--
-- SWITCH PROVIDER HERE:
--   "mason"  -> (Active) Install language servers easily inside Nvim via `:Mason`
--   "native" -> Lightweight mode: uses only servers you install via brew / apt
-- ============================================================================
local ACTIVE_LSP = "mason"

-- Servers to auto-install when ACTIVE_LSP == "mason"
-- Tip: Run `:Mason` anytime to browse & install more (e.g. "pyright", "ts_ls", "ruff")
local MASON_SERVERS = {
  "lua_ls", -- Lua autocomplete & diagnostics for editing your Neovim config
}

-- System language servers to auto-enable if already installed on your OS PATH
local SYSTEM_SERVERS = {
  clangd = "clangd",                   -- C / C++ (comes with macOS Xcode CLI tools / llvm)
  pyright = "pyright-langserver",      -- Python
  ruff = "ruff",                       -- Python fast linter/formatter
  ts_ls = "typescript-language-server", -- TypeScript / JavaScript
  gopls = "gopls",                     -- Go
  lua_ls = "lua-language-server",      -- Lua
}

-- ----------------------------------------------------------------------------
-- Shared Diagnostics UI & LspAttach Shortcuts (runs for both providers)
-- ----------------------------------------------------------------------------
local function setup_lsp_defaults()
  -- Clean rounded popups & inline diagnostic messages
  vim.diagnostic.config({
    severity_sort = true,
    virtual_text = { spacing = 4, prefix = "●" },
    float = { border = "rounded", source = "if_many" },
  })

  -- Teach lua_ls about Neovim's global `vim` table so config files have 0 warnings
  vim.lsp.config("lua_ls", {
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        diagnostics = { globals = { "vim", "Snacks" } },
        workspace = {
          checkThirdParty = false,
          library = { vim.env.VIMRUNTIME },
        },
      },
    },
  })

  -- Enable any system-installed language servers automatically
  for server, binary in pairs(SYSTEM_SERVERS) do
    if vim.fn.executable(binary) == 1 then
      vim.lsp.enable(server)
    end
  end

  -- Attach intuitive LSP shortcuts only in buffers that have an active server
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true }),
    callback = function(ev)
      local map = function(keys, func, desc)
        vim.keymap.set("n", keys, func, { buffer = ev.buf, desc = "LSP: " .. desc })
      end

      map("gd", vim.lsp.buf.definition, "Go to definition")
      map("gD", vim.lsp.buf.declaration, "Go to declaration")
      map("gr", vim.lsp.buf.references, "Show references")
      map("gi", vim.lsp.buf.implementation, "Go to implementation")
      map("K", function()
        vim.lsp.buf.hover({ border = "rounded" })
      end, "Hover documentation")
      map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
      map("<leader>ca", vim.lsp.buf.code_action, "Code actions")
      map("<leader>d", vim.diagnostic.open_float, "Show line diagnostics")
      map("[d", function()
        vim.diagnostic.jump({ count = -1, float = true })
      end, "Previous diagnostic")
      map("]d", function()
        vim.diagnostic.jump({ count = 1, float = true })
      end, "Next diagnostic")
    end,
  })
end

-- Shared code formatter (`<Space>fm` formats with external tool or falls back to LSP)
local formatter_spec = {
  "stevearc/conform.nvim",
  keys = {
    {
      "<leader>fm",
      function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end,
      mode = { "n", "v" },
      desc = "Format file or selection",
    },
  },
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      python = { "ruff_format", "black", stop_after_first = true },
      cpp = { "clang-format" },
      c = { "clang-format" },
      javascript = { "prettier" },
      typescript = { "prettier" },
      json = { "prettier" },
    },
  },
}

local providers = {
  -- 1. Mason-managed LSPs + system servers + Conform formatter
  ["mason"] = {
    {
      "neovim/nvim-lspconfig",
      event = { "BufReadPre", "BufNewFile" },
      dependencies = {
        { "mason-org/mason.nvim", opts = { ui = { border = "rounded" } } },
        {
          "mason-org/mason-lspconfig.nvim",
          opts = { ensure_installed = MASON_SERVERS },
        },
      },
      config = setup_lsp_defaults,
    },
    formatter_spec,
  },

  -- 2. Native OS-managed LSPs only (no Mason downloader) + Conform formatter
  ["native"] = {
    {
      "neovim/nvim-lspconfig",
      event = { "BufReadPre", "BufNewFile" },
      config = setup_lsp_defaults,
    },
    formatter_spec,
  },
}

local selected = assert(
  providers[ACTIVE_LSP],
  "Unknown ACTIVE_LSP in lsp.lua: " .. tostring(ACTIVE_LSP)
)
return selected
