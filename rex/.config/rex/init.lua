-- ============================================================================
-- Rex Configuration (~/.config/rex/init.lua) — macOS
-- ============================================================================
-- Managed via GNU Stow from ~/dotfile/rex/.config/rex/init.lua
-- Validate: rex config check
-- Reload:   rex config reload  (or press Cmd+\)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Keybindings (migrated from Rex GUI shortcuts.json)
-- ----------------------------------------------------------------------------
-- Unbind defaults that are being swapped
rex.unbind("shift+cmd+n")
rex.unbind("cmd+n")
rex.unbind("alt+cmd+n")

-- Swap New Window (Cmd+N) and New Session (Shift+Cmd+N)
rex.bind("cmd+n", "client.window.new")
rex.bind("shift+cmd+n", "session.new")
rex.bind("alt+shift+cmd+n", "session.new.on_host")

-- Reload Rex config
rex.bind("cmd+\\", "client.config.reload")

-- ----------------------------------------------------------------------------
-- Program Resume Trust Rules
-- ----------------------------------------------------------------------------
-- Rex ships with 8 built-in resume rules active by default:
--   claude, codex, copilot, crush, gemini, opencode, pi, vibe
--
-- Customize or add rules with rex.set("resume.trust.<name>", ...), e.g.:
--   rex.set("resume.trust.claude.flags.--dangerously-skip-permissions", "drop")
--   rex.set("resume.trust.ssh", {
--     command = { "ssh", rex.match.any },
--     flags = { ["-A"] = "keep" },
--     detect = true,
--   })

-- ----------------------------------------------------------------------------
-- macOS GUI Preferences Snapshot (reference only — stored in macOS plist)
-- ----------------------------------------------------------------------------
-- This version of Rex stores GUI appearance/font/layout settings in:
--   ~/Library/Preferences/com.superlogical.rex.plist
-- (rex.set() does not yet support GUI appearance keys.)
--
-- Current macOS GUI settings:
--   Appearance:    dark (interfaceStyle = blendTheme, advanced customization on)
--   Themes:        dark = charcoal-atelier, light = coastal-linen
--   Font:          JetBrains Mono NL, 16pt (smoothing on, smooth scrolling on)
--   Cursor:        gradient shader enabled, inactivePaneFadeMode = both
--   Layout:        left sidebar (181px), horizontal top tabs, toolbar onHover
--   Server / Dev:  bundled server, auto-restart on, remoteControl on, dev mode on
