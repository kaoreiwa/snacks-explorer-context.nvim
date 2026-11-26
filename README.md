# snacks-explorer-context.nvim

Snacks Explorer で深い階層をスクロールするとき、親ディレクトリを一覧の上部に固定表示します。固定表示には Explorer と同じアイコンとハイライトが使われます。

## lazy.nvim での導入

Neovim の設定に `lua/plugins/snacks-explorer-context.lua` を追加します。

```lua
return { "kaoreiwa/snacks-explorer-context.nvim" }
```

lazy.nvim が依存プラグインの Snacks を導入し、親ディレクトリの固定表示を有効にします。このリポジトリは非公開なので、Git にはリポジトリを読み取れる認証情報が必要です。

## 設定

`opts` で初期値を変更できます。

```lua
return {
  "kaoreiwa/snacks-explorer-context.nvim",
  opts = { highlight = "TreesitterContext" },
}
```

lazy.nvim を使わない場合は、両方のプラグインを `runtimepath` に追加し、`require("snacks").setup(...)` の後に `require("snacks_explorer_context").setup(opts)` を呼び出します。

| オプション | 初期値 | 挙動 |
| --- | --- | --- |
| `max_lines` | `6` | 固定表示する最大行数。`0` で無効になります。 |
| `cursor_overlap` | `"scroll"` | 固定表示がカーソル行に重なるときの動作。`"scroll"` は選択項目を保ったまま一覧をスクロールし、`"shrink"` は固定表示の行数を減らします。 |
| `highlight` | `"NormalFloat"` | 固定表示のフローティングウィンドウに使うハイライトグループ。テーマで定義されていれば `"TreesitterContext"` も指定できます。 |

このプラグインは Snacks の内部描画処理を使います。逆順のリストでは親ディレクトリを固定表示しません。Neovim 0.12.5 と Snacks のコミット `882c996cf28183f4d63640de0b4c02ec886d01f2` で動作確認済みです。
