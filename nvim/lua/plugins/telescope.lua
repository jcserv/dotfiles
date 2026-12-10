-- Telescope configuration for VSCode-like search experience
return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  config = function()
    -- Check if ripgrep is installed for live_grep functionality
    if vim.fn.executable("rg") == 0 then
      vim.notify(
        "ripgrep is not installed. live_grep will not work.\nInstall it with: brew install ripgrep",
        vim.log.levels.WARN
      )
    end

    require("telescope").setup({
      defaults = {
        -- Makes search feel more responsive
        layout_strategy = "horizontal",
        layout_config = {
          horizontal = {
            prompt_position = "top",
            preview_width = 0.55,
          },
        },
        sorting_strategy = "ascending",
        -- Show search results as you type
        dynamic_preview_title = true,
        -- Exclude .git directory from search
        file_ignore_patterns = {
          "%.git/",
          "%.git\\",
          "node_modules/",
          "%.cache/",
        },
      },
      pickers = {
        find_files = {
          -- Faster file finding without preview
          previewer = false,
        },
        live_grep = {
          -- Search in workspace similar to VSCode Cmd+Shift+F
          additional_args = function()
            return { "--hidden" } -- Include hidden files
          end,
        },
        commands = {
          -- Command palette style - uses default layout
        },
      },
    })
  end,
}
