# snacks-explorer-context.nvim

Keep parent directories visible at the top of the Snacks Explorer as you scroll through a deep tree. The pinned lines use the Explorer's own formatter, including its icons and highlights.

## Local installation

Add this to your lazy.nvim specs. Set `dir` to the path of this repository.

```lua
return {
  {
    "folke/snacks.nvim",
    dependencies = {
      { dir = vim.fn.expand("~/snacks-explorer-context.nvim") },
    },
    opts = function(_, opts)
      opts.explorer = opts.explorer or { enabled = true }
      opts.picker = opts.picker or {}
      opts.picker.sources = opts.picker.sources or {}
      local sources = opts.picker.sources
      sources.explorer = sources.explorer or {}

      require("snacks_explorer_context").configure(sources.explorer, {
        max_lines = 6,
        cursor_overlap = "scroll",
        highlight = "NormalFloat",
      })
    end,
  },
}
```

For a configuration without lazy.nvim, put both plugins on the runtimepath and call `configure(opts.picker.sources.explorer, options)` before passing `opts` to `require("snacks").setup(opts)`.

| Option | Default | Behavior |
| --- | --- | --- |
| `max_lines` | `6` | Maximum pinned rows. Set to `0` to disable. |
| `cursor_overlap` | `"scroll"` | Scroll the list while keeping its selection. Use `"shrink"` to reduce the number of pinned rows instead. |
| `highlight` | `"NormalFloat"` | Highlight group for the floating window. Set it to `"TreesitterContext"` if your theme defines that group. |

The plugin uses Snacks' internal list rendering methods and skips reversed lists. Verified with Neovim 0.12.5 and Snacks commit `882c996cf28183f4d63640de0b4c02ec886d01f2`.
