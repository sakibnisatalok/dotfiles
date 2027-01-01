-- ============================================================================
-- Feature: Git Gutter Signs, Diffs & Blame (lua/plugins/git.lua)
-- ============================================================================
-- Shows added/modified/deleted lines in the left gutter, previews hunk diffs,
-- and toggles inline git blame (similar to Zed's inline blame).
--
-- SWITCH PROVIDER HERE:
--   "gitsigns"  -> (Active) Full git hunk actions, inline blame, diff preview
--   "mini-diff" -> Minimal, ultra-fast gutter signs + inline diff overlay toggle
-- ============================================================================
local ACTIVE_GIT = "gitsigns"

local providers = {
  -- 1. Gitsigns (Feature-rich hunk navigation, blame, and diff popups)
  ["gitsigns"] = {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
      },
      preview_config = { border = "rounded" },
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local map = function(keys, func, desc)
          vim.keymap.set("n", keys, func, { buffer = bufnr, desc = "Git: " .. desc })
        end

        map("]c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Next changed hunk")

        map("[c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Previous changed hunk")

        map("<leader>gp", gs.preview_hunk, "Preview hunk diff")
        map("<leader>gb", gs.toggle_current_line_blame, "Toggle inline git blame")
        map("<leader>gr", gs.reset_hunk, "Reset current hunk")
      end,
    },
  },

  -- 2. Mini.diff (Minimalist gutter indicators & inline overlay)
  ["mini-diff"] = {
    "nvim-mini/mini.diff",
    version = "*",
    event = { "BufReadPre", "BufNewFile" },
    keys = {
      {
        "<leader>go",
        function() require("mini.diff").toggle_overlay(0) end,
        desc = "Git: Toggle inline diff overlay",
      },
    },
    opts = {
      view = {
        style = "sign",
        signs = { add = "▎", change = "▎", delete = "" },
      },
    },
  },
}

local selected = assert(
  providers[ACTIVE_GIT],
  "Unknown ACTIVE_GIT in git.lua: " .. tostring(ACTIVE_GIT)
)
return selected
