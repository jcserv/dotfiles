-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local keymap = vim.keymap.set

-- VSCode-like keybindings for macOS

-- Swap j and k (j = up, k = down)
keymap({ "n", "v" }, "j", "k", { desc = "Move up" })
keymap({ "n", "v" }, "k", "j", { desc = "Move down" })
keymap({ "n", "v" }, "gj", "gk", { desc = "Move up (display line)" })
keymap({ "n", "v" }, "gk", "gj", { desc = "Move down (display line)" })

-- VSCode-like visual selection with Shift+arrows and Shift+h/j/k/l
-- Shift+arrow keys for visual selection
keymap("n", "<S-Up>", "vk", { desc = "Select up" })
keymap("n", "<S-Down>", "vj", { desc = "Select down" })
keymap("n", "<S-Left>", "vh", { desc = "Select left" })
keymap("n", "<S-Right>", "vl", { desc = "Select right" })

-- Continue selection in visual mode
keymap("v", "<S-Up>", "k", { desc = "Extend selection up" })
keymap("v", "<S-Down>", "j", { desc = "Extend selection down" })
keymap("v", "<S-Left>", "h", { desc = "Extend selection left" })
keymap("v", "<S-Right>", "l", { desc = "Extend selection right" })

-- Shift+h/j/k/l for visual selection (respecting your swapped j/k)
keymap("n", "<S-j>", "vk", { desc = "Select up" })
keymap("n", "<S-k>", "vj", { desc = "Select down" })
keymap("n", "<S-h>", "vh", { desc = "Select left" })
keymap("n", "<S-l>", "vl", { desc = "Select right" })

-- Continue selection in visual mode with Shift+h/j/k/l
keymap("v", "<S-j>", "k", { desc = "Extend selection up" })
keymap("v", "<S-k>", "j", { desc = "Extend selection down" })
keymap("v", "<S-h>", "h", { desc = "Extend selection left" })
keymap("v", "<S-l>", "l", { desc = "Extend selection right" })

-- Cmd+F: Search in current file
keymap("n", "<D-f>", function()
  local search = vim.fn.input("Search: ")
  if search ~= "" then
    vim.fn.setreg("/", search)
    vim.cmd("set hlsearch")
    vim.fn.search(search)
  end
end, { desc = "Search in current file" })

-- Tab/Shift+Tab: Cycle through search matches (when searching)
keymap("n", "<Tab>", "n", { desc = "Next search match" })
keymap("n", "<S-Tab>", "N", { desc = "Previous search match" })

-- Cmd+Shift+F: Search in workspace (Telescope live grep)
keymap("n", "<D-F>", "<cmd>Telescope live_grep<cr>", { desc = "Search in workspace" })

-- Cmd+R: Replace with cursor between slashes
keymap("n", "<D-r>", function()
  local search_term = vim.fn.getreg("/")
  if search_term == "" then
    search_term = vim.fn.expand("<cword>")
  end
  vim.api.nvim_feedkeys(":%s/" .. vim.fn.escape(search_term, "/\\") .. "//gc", "n", false)
  -- Move cursor left to position between slashes
  vim.defer_fn(function()
    local pos = vim.api.nvim_win_get_cursor(0)
    vim.api.nvim_win_set_cursor(0, { pos[1], pos[2] - 3 })
  end, 10)
end, { desc = "Replace in file" })

-- Cmd+P: Quick file finder
keymap("n", "<D-p>", "<cmd>Telescope find_files<cr>", { desc = "Find files" })

-- Cmd+Shift+P: Command palette
keymap("n", "<D-P>", "<cmd>Telescope commands<cr>", { desc = "Command palette" })

-- Cmd+B: Toggle Neo-tree sidebar
keymap("n", "<D-b>", "<cmd>Neotree toggle<cr>", { desc = "Toggle file explorer" })

-- Cmd+[ and Cmd+]: Cycle through tabs
keymap("n", "<D-[>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
keymap("n", "<D-]>", "<cmd>bnext<cr>", { desc = "Next Buffer" })

-- Cmd+/: Toggle comment
keymap({ "n", "v" }, "<D-/>", function()
  require("Comment.api").toggle.linewise.current()
end, { desc = "Toggle comment" })
keymap("v", "<D-/>", "<esc><cmd>lua require('Comment.api').toggle.linewise(vim.fn.visualmode())<cr>", { desc = "Toggle comment" })

-- Cmd+A: Select all
keymap("n", "<D-a>", "ggVG", { desc = "Select all" })

-- Esc: Focus Neo-tree when in editor
keymap("n", "<Esc>", function()
  -- Check if Neo-tree is open
  local manager = require("neo-tree.sources.manager")
  local state = manager.get_state("filesystem")
  if state.winid and vim.api.nvim_win_is_valid(state.winid) then
    vim.api.nvim_set_current_win(state.winid)
  else
    -- If Neo-tree is not open, open it and focus
    vim.cmd("Neotree focus")
  end
end, { desc = "Focus file explorer" })
