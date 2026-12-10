-- Comment plugin configuration for VSCode-like Cmd+/ commenting
return {
  "numToStr/Comment.nvim",
  event = "VeryLazy",
  config = function()
    require("Comment").setup({
      -- VSCode-like commenting behavior
      toggler = {
        line = "gcc", -- Keep default line comment toggle
        block = "gbc", -- Keep default block comment toggle
      },
      opleader = {
        line = "gc",
        block = "gb",
      },
      -- Cmd+/ is handled in keymaps.lua
    })
  end,
}
