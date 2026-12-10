-- Neo-tree configuration for VSCode-like experience
return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    close_if_last_window = false, -- Don't close Neo-tree if it's the last window
    popup_border_style = "rounded",
    enable_git_status = true,
    enable_diagnostics = true,
    open_files_do_not_replace_types = { "terminal", "trouble", "qf" }, -- Keep these window types

    window = {
      position = "left", -- Sidebar on the left like VSCode
      width = 30, -- Sidebar width
      mapping_options = {
        noremap = true,
        nowait = true,
      },
      mappings = {
        -- When in Neo-tree, Esc returns to editor
        ["<Esc>"] = function(state)
          -- Get the last window that was focused before Neo-tree
          vim.cmd("wincmd p")
        end,
        -- Enter or 'o' opens file but keeps Neo-tree open
        ["<cr>"] = "open",
        ["o"] = "open",
      },
    },

    filesystem = {
      follow_current_file = {
        enabled = true, -- Find and focus the current file in the tree
      },
      hijack_netrw_behavior = "open_default", -- Open Neo-tree as sidebar when opening directories
      use_libuv_file_watcher = true, -- Auto-refresh on file changes
      filtered_items = {
        visible = true, -- Show hidden files
        hide_dotfiles = false, -- Don't hide dotfiles
        hide_gitignored = false, -- Don't hide gitignored files
        hide_by_name = {
          -- Add any files you want to hide here
        },
        never_show = {
          ".DS_Store",
          "thumbs.db",
          ".git",
        },
      },
      window = {
        mappings = {
          -- Space to confirm/open file (like Enter)
          ["<space>"] = "open",
        },
      },
    },

    -- When opening a file from Neo-tree, open it in a split next to Neo-tree
    event_handlers = {
      {
        event = "file_opened",
        handler = function(file_path)
          -- Don't close Neo-tree when opening a file
          -- require("neo-tree.command").execute({ action = "close" })
        end,
      },
    },
  },
}
