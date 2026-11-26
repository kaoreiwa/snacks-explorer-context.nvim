# snacks-explorer-context.nvim

Keep parent directories visible at the top of the Snacks Explorer as you scroll through a deep tree. The pinned lines use the Explorer's own formatter, including its icons and highlights.

## Installation with lazy.nvim

Add `lua/plugins/snacks-explorer-context.lua` to your Neovim config:

```lua
return { "kaoreiwa/snacks-explorer-context.nvim" }
```

lazy.nvim installs Snacks as a dependency and configures the context automatically. This repository is private, so Git needs credentials with access to it.

## Configuration

Pass `opts` to customize the defaults:

```lua
return {
  "kaoreiwa/snacks-explorer-context.nvim",
  opts = { highlight = "TreesitterContext" },
}
```

Without lazy.nvim, add both plugins to the runtimepath and call `require("snacks_explorer_context").setup(opts)` after `require("snacks").setup(...)`.

| Option | Default | Behavior |
| --- | --- | --- |
| `max_lines` | `6` | Maximum pinned rows. Set to `0` to disable. |
| `cursor_overlap` | `"scroll"` | Scroll the list while keeping its selection. Use `"shrink"` to reduce the number of pinned rows instead. |
| `highlight` | `"NormalFloat"` | Highlight group for the floating window. Set it to `"TreesitterContext"` if your theme defines that group. |

The plugin uses Snacks' internal list rendering methods and skips reversed lists. Verified with Neovim 0.12.5 and Snacks commit `882c996cf28183f4d63640de0b4c02ec886d01f2`.
