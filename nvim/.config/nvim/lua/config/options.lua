-- ============================================================================
-- Core Editor Options (lua/config/options.lua)
-- ============================================================================
-- Mirrors your .vimrc and Zed editor settings, tuned for Rex CLI (libghostty).
-- ============================================================================

-- Leader key MUST be set before plugins load (Space, matching .vimrc & Zed)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt

-- ----------------------------------------------------------------------------
-- Line Numbers & Gutter
-- ----------------------------------------------------------------------------
opt.number = true         -- Show current line's actual number
opt.relativenumber = true -- Relative numbers on other lines for fast 5j / 10k jumps
opt.numberwidth = 2       -- Minimum gutter width (matches Zed min_line_number_digits: 2)
opt.signcolumn = "yes"    -- Keep left icon gutter always open so text never shifts
opt.cursorline = true     -- Highlight current line subtly (like Zed active_line)

-- ----------------------------------------------------------------------------
-- Indentation & Soft Wrapping (Matches .vimrc & Zed tab_size: 2)
-- ----------------------------------------------------------------------------
opt.expandtab = true      -- Insert spaces instead of tab characters
opt.tabstop = 2           -- 1 tab = 2 spaces visually
opt.shiftwidth = 2        -- Auto-indent uses 2 spaces
opt.softtabstop = 2       -- Backspace deletes 2 spaces at a time
opt.smartindent = true    -- Smart auto-indenting on new lines
opt.wrap = true           -- Soft-wrap long lines to window width (matches Zed)
opt.linebreak = true      -- Wrap cleanly at word boundaries, not mid-word
opt.breakindent = true    -- Keep wrapped lines indented cleanly

-- ----------------------------------------------------------------------------
-- Search Behavior (Case-insensitive unless you type an uppercase letter)
-- ----------------------------------------------------------------------------
opt.ignorecase = true     -- "foo" matches "foo" and "FOO"
opt.smartcase = true      -- "Foo" matches only "Foo" (exact case)
opt.hlsearch = true       -- Highlight search matches (press <Esc> to clear)
opt.incsearch = true      -- Preview search matches live while typing

-- ----------------------------------------------------------------------------
-- Window Splits, Scrolling & Mouse
-- ----------------------------------------------------------------------------
opt.splitright = true     -- Vertical splits (:vsplit) open on the right
opt.splitbelow = true     -- Horizontal splits (:split) open below
opt.scrolloff = 5         -- Keep 5 lines visible above/below cursor when scrolling
opt.sidescrolloff = 8     -- Keep 8 columns visible left/right when unwrap is used
opt.mouse = "a"           -- Full mouse support inside Rex (click, scroll, drag borders)

-- ----------------------------------------------------------------------------
-- Colors, Clipboard & Rex Terminal Responsiveness
-- ----------------------------------------------------------------------------
opt.termguicolors = true  -- Enable 24-bit TrueColor for Rex / Ghostty themes
opt.showmode = false      -- Hide "-- INSERT --" text (shown cleanly in statusline)
opt.clipboard = "unnamedplus" -- Sync y/p directly with macOS & Rex OSC-52 clipboard
opt.updatetime = 250      -- Faster LSP hover / git sign updates (default is 4000ms)
opt.timeoutlen = 400      -- Snappy leader-key chord response (400ms)
opt.ttimeoutlen = 10      -- Instant Escape key response in terminal

-- ----------------------------------------------------------------------------
-- File Safety & Persistent Undo
-- ----------------------------------------------------------------------------
opt.undofile = true       -- Save undo history to disk so u/<C-r> works even after quitting!
opt.swapfile = false      -- Avoid noisy .swp lock prompts
opt.confirm = true        -- Ask to save unsaved changes instead of failing on :q
