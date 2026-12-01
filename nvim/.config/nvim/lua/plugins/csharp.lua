return {
  {
    -- Roslyn LS: the same C# language server VS Code uses
    -- Server: dotnet tool install -g roslyn-language-server --prerelease
    "seblyng/roslyn.nvim",
    ft = { "cs" },
    dependencies = { "hrsh7th/cmp-nvim-lsp" },
    opts = {
      -- Unity generates the .sln at the project root; search upward for it
      broad_search = true,
      -- Let roslyn watch files (Unity regenerates .csproj files often)
      filewatching = "roslyn",
    },
    config = function(_, opts)
      vim.lsp.config("roslyn", {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
        settings = {
          ["csharp|inlay_hints"] = {
            csharp_enable_inlay_hints_for_implicit_object_creation = true,
            csharp_enable_inlay_hints_for_implicit_variable_types = true,
          },
          ["csharp|background_analysis"] = {
            dotnet_analyzer_diagnostics_scope = "openFiles",
            dotnet_compiler_diagnostics_scope = "fullSolution",
          },
          ["csharp|completion"] = {
            dotnet_show_completion_items_from_unimported_namespaces = true,
          },
        },
      })
      require("roslyn").setup(opts)
    end,
  },
}
