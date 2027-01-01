-- ============================================================================
-- Core Keymaps & Rex CLI Integration (lua/config/keymaps.lua)
-- ============================================================================
-- Tip: <leader> is Space. All plugin-specific keymaps live inside their own
-- file in lua/plugins/*.lua so removing a module removes its shortcuts cleanly.
-- ============================================================================

local map = vim.keymap.set

-- ----------------------------------------------------------------------------
-- Essential File Actions (Matches your .vimrc & Zed keymap.json)
-- ----------------------------------------------------------------------------
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save current file" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit current window" })
map("n", "<leader>Q", "<cmd>qa<CR>", { desc = "Quit all windows" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })

-- ----------------------------------------------------------------------------
-- Smooth Movement on Soft-Wrapped Lines & Centered Scrolling
-- ----------------------------------------------------------------------------
-- Move visually up/down across wrapped lines unless a count like 5j is given
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Keep cursor centered vertically when jumping half-pages
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll half-page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll half-page up (centered)" })

-- Keep visual selection active when indenting blocks with < or >
map("v", "<", "<gv", { desc = "Indent left and keep selection" })
map("v", ">", ">gv", { desc = "Indent right and keep selection" })

-- ----------------------------------------------------------------------------
-- Window Split & Buffer Navigation
-- ----------------------------------------------------------------------------
map("n", "<C-h>", "<C-w>h", { desc = "Focus left split" })
map("n", "<C-j>", "<C-w>j", { desc = "Focus lower split" })
map("n", "<C-k>", "<C-w>k", { desc = "Focus upper split" })
map("n", "<C-l>", "<C-w>l", { desc = "Focus right split" })

map("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Split window right" })
map("n", "<leader>sh", "<cmd>split<CR>", { desc = "Split window below" })

-- Switch & close open file buffers
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous open buffer" })
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next open buffer" })
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Close current buffer" })

-- ----------------------------------------------------------------------------
-- Rex CLI Integration (<Space>r...)
-- ----------------------------------------------------------------------------
-- When running inside a Rex terminal pane, Rex sets $REX_BLOCK and puts `rex`
-- on PATH. These helpers open real native Rex panes right next to Neovim
-- (and fall back cleanly to a Neovim split terminal if opened outside Rex).
-- ----------------------------------------------------------------------------
local function open_rex_split(direction, cmd_args)
  local rex_block = vim.env.REX_BLOCK
  local cwd = vim.fn.getcwd()

  if rex_block and rex_block ~= "" and vim.fn.executable("rex") == 1 then
    local args = { "rex", "split", "-b", rex_block, "-c", cwd, "--split=" .. direction }
    if cmd_args and #cmd_args > 0 then
      table.insert(args, "--")
      vim.list_extend(args, cmd_args)
    end
    vim.system(args, { detach = true })
  else
    -- Fallback outside Rex (e.g. plain Ghostty or SSH): use Neovim's terminal
    local split_cmd = (direction == "right") and "vsplit" or "split"
    if cmd_args and #cmd_args > 0 then
      vim.cmd(split_cmd .. " | terminal " .. table.concat(cmd_args, " "))
    else
      vim.cmd(split_cmd .. " | terminal")
    end
  end
end

map("n", "<leader>rt", function()
  open_rex_split("right")
end, { desc = "Rex: Open terminal pane to the right" })

map("n", "<leader>rb", function()
  open_rex_split("below")
end, { desc = "Rex: Open terminal pane below" })

map("n", "<leader>rr", function()
  vim.cmd("silent! write")
  local file = vim.fn.expand("%:p")
  local ft = vim.bo.filetype
  local run_cmd

  if ft == "cpp" then
    local out = vim.fn.expand("%:p:r")
    run_cmd = string.format("g++ -std=c++20 %s -o %s && %s; exec $SHELL",
      vim.fn.shellescape(file), vim.fn.shellescape(out), vim.fn.shellescape(out))
  elseif ft == "c" then
    local out = vim.fn.expand("%:p:r")
    run_cmd = string.format("cc %s -o %s && %s; exec $SHELL",
      vim.fn.shellescape(file), vim.fn.shellescape(out), vim.fn.shellescape(out))
  elseif ft == "python" then
    run_cmd = string.format("python3 %s; exec $SHELL", vim.fn.shellescape(file))
  elseif ft == "sh" or ft == "zsh" or ft == "bash" then
    run_cmd = string.format("bash %s; exec $SHELL", vim.fn.shellescape(file))
  elseif ft == "javascript" then
    run_cmd = string.format("node %s; exec $SHELL", vim.fn.shellescape(file))
  else
    vim.notify("No runner configured for filetype: " .. ft, vim.log.levels.WARN)
    return
  end

  open_rex_split("right", { "sh", "-c", run_cmd })
end, { desc = "Rex: Save and run current file in right pane" })
