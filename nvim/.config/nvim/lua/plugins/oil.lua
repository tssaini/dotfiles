return {
  {
    "stevearc/oil.nvim",
    lazy = false,
    opts = {
      default_file_explorer = true,
      view_options = { show_hidden = true },
      keymaps = {
        ["<C-h>"] = false,
        ["<C-l>"] = false,
      },
    },
    config = function(_, opts)
      require("oil").setup(opts)

      local map = vim.keymap.set
      map("n", "-", "<cmd>Oil<CR>", { noremap = true, silent = true })
      map("n", "<leader>o", function() require("oil").toggle_float() end, { noremap = true, silent = true })
    end,
  },
}
