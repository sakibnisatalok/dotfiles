-- ============================================================================
-- Feature: Autocompletion & Auto-Pairs (lua/plugins/completion.lua)
-- ============================================================================
-- Popup suggestions while typing (LSP symbols, file paths, snippets, words in
-- buffer) plus automatic closing of brackets/quotes `()`, `{}`, `""`.
--
-- SWITCH PROVIDER HERE:
--   "blink"    -> (Active) Modern, fast single-plugin completion engine
--   "nvim-cmp" -> Classic multi-plugin Neovim completion engine
--   "native"   -> Zero-plugin built-in Neovim 0.13 LSP completion (<C-n>/<C-p>)
-- ============================================================================
local ACTIVE_COMPLETION = "blink"

-- Lightweight auto-closing brackets/quotes shared across all completion modes
local autopairs_spec = {
  "nvim-mini/mini.pairs",
  version = "*",
  event = "InsertEnter",
  opts = {},
}

local providers = {
  -- 1. Blink.cmp (Fast prebuilt Rust fuzzy matcher, minimal config)
  ["blink"] = {
    {
      "saghen/blink.cmp",
      version = "1.*", -- Downloads prebuilt binary (no Rust compiler needed)
      event = "InsertEnter",
      dependencies = { "rafamadriz/friendly-snippets" },
      opts = {
        -- Keymap styles you can pick:
        --   "default"   : <C-n>/<C-p> to move, <C-y> to accept (Enter always makes newline)
        --   "enter"     : <Tab>/<Down>/<Up> to pick, <Enter> accepts ONLY if you picked an item
        --   "super-tab" : <Tab> accepts/jumps snippets
        keymap = {
          preset = "enter",
          ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
          ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
        },
        appearance = {
          nerd_font_variant = "mono",
        },
        completion = {
          -- Don't hijack Enter unless you explicitly select an item with Tab/Arrows
          list = { selection = { preselect = false, auto_insert = false } },
          menu = { border = "rounded" },
          documentation = {
            auto_show = true,
            auto_show_delay_ms = 200,
            window = { border = "rounded" },
          },
        },
        signature = {
          enabled = true,
          window = { border = "rounded" },
        },
        sources = {
          default = { "lsp", "path", "snippets", "buffer" },
        },
      },
    },
    autopairs_spec,
  },

  -- 2. nvim-cmp (Classic ecosystem standard)
  ["nvim-cmp"] = {
    {
      "hrsh7th/nvim-cmp",
      event = "InsertEnter",
      dependencies = {
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-path",
        "hrsh7th/cmp-buffer",
      },
      config = function()
        local cmp = require("cmp")
        cmp.setup({
          window = {
            completion = cmp.config.window.bordered(),
            documentation = cmp.config.window.bordered(),
          },
          mapping = cmp.mapping.preset.insert({
            ["<C-Space>"] = cmp.mapping.complete(),
            ["<CR>"] = cmp.mapping.confirm({ select = false }),
            ["<Tab>"] = cmp.mapping.select_next_item(),
            ["<S-Tab>"] = cmp.mapping.select_prev_item(),
          }),
          sources = cmp.config.sources({
            { name = "nvim_lsp" },
            { name = "path" },
            { name = "buffer" },
          }),
        })
      end,
    },
    autopairs_spec,
  },

  -- 3. Native Neovim 0.13 LSP completion (0 autocomplete plugins)
  ["native"] = {
    {
      dir = vim.fn.stdpath("config"),
      name = "native-lsp-completion",
      event = "LspAttach",
      config = function()
        vim.opt.completeopt = { "menuone", "noselect", "popup" }
        vim.api.nvim_create_autocmd("LspAttach", {
          group = vim.api.nvim_create_augroup("UserNativeCompletion", { clear = true }),
          callback = function(ev)
            local client = vim.lsp.get_client_by_id(ev.data.client_id)
            if client and client:supports_method("textDocument/completion") then
              vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
            end
          end,
        })
      end,
    },
    autopairs_spec,
  },
}

local selected = assert(
  providers[ACTIVE_COMPLETION],
  "Unknown ACTIVE_COMPLETION in completion.lua: " .. tostring(ACTIVE_COMPLETION)
)
return selected
