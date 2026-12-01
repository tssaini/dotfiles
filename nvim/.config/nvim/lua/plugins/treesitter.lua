return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({
        ensure_installed = { "go", "gomod", "gosum", "gowork", "c_sharp", "lua", "vim", "vimdoc" },
      })
    end,
  },
}
