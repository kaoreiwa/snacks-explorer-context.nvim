return {
  "snacks-explorer-context.nvim",
  main = "snacks_explorer_context",
  lazy = false,
  opts = {},
  dependencies = {
    {
      "folke/snacks.nvim",
      opts = {
        explorer = { enabled = true },
        picker = { enabled = true },
      },
    },
  },
}
