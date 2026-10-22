# basicnext-vim

**Version 0.6.6** — Basic Next **0.6.5** language support for Vim and Neovim, in canonical Vimscript. This plugin release does not change the language.

## Quick Install (Terminal One-Liner)

### Vim

```sh
mkdir -p ~/.vim/pack/plugins/start && git clone https://github.com/cquintella/basicnext-vim.git ~/.vim/pack/plugins/start/basicnext-vim
```

### Neovim

```sh
mkdir -p ~/.local/share/nvim/site/pack/plugins/start && git clone https://github.com/cquintella/basicnext-vim.git ~/.local/share/nvim/site/pack/plugins/start/basicnext-vim
```

### Both Editors

```sh
mkdir -p ~/.vim/pack/plugins/start ~/.local/share/nvim/site/pack/plugins/start && git clone https://github.com/cquintella/basicnext-vim.git ~/.vim/pack/plugins/start/basicnext-vim && cp -R ~/.vim/pack/plugins/start/basicnext-vim ~/.local/share/nvim/site/pack/plugins/start/
```

---

## Installation via Plugin Managers

### vim-plug

```vim
Plug 'cquintella/basicnext-vim'
```

### Pathogen

```sh
git clone https://github.com/cquintella/basicnext-vim.git ~/.vim/bundle/basicnext-vim
```

### Local Checkout

```vim
set runtimepath+=/path/to/basicnext-vim
```

---

## What It Provides

* **Automatic Filetype**: Associates `*.bn` files with `filetype=basicnext`.
* **Syntax Highlighting**: Conforms to Basic Next 0.6 grammar with distinct colors (Green commands, Yellow variables, Cyan/Blue types, Red strings, Lilac structures and functions, Orange loops, Dark Yellow constants and numbers).
* **Smart Indentation**: Automatically indents and aligns blocks (`FUNCTION`, `IF`/`ELSE`, `WHILE`, `FOR`, `CLASS`, `STRUCT`, `INTERFACE`, `REPEAT`/`UNTIL`).
* **ALLCAPS Autocomplete**: Native `omnifunc` (`<C-X><C-O>`) matching case-insensitively and completing in ALLCAPS.
* **Auto-Capitalization**: Automatically uppercases reserved keywords upon typing space/punctuation (enabled by default; toggle with `let g:basicnext_auto_caps = 0`).
* **Formatting**:
  * Reindent with `=` (`==` for line, `gg=G` for entire file).
  * Semantic format with `:BnFormat` or `gq` operator (uppercases keywords outside comments/strings and normalizes `END KEYWORD` spacing).
* **Block Navigation**: `%` navigates between block openings and closers using Vim's built-in `matchit`.
* **Keyword manual**: On first load, and again when the manual version changes, the plugin downloads `en/21_keywords.md` (Appendix A of the tutorial book) with `curl`. `K` on a keyword opens that entry. `END FUNCTION`, `END FOR` and the other two-word forms are one entry. In a GUI, and in a terminal that supports `balloonevalterm`, resting the mouse on the word shows the same text. `:BnKeywordManual` downloads the file again. Set `let g:basicnext_keyword_manual = 0` to skip the download, or `let g:basicnext_keyword_manual_url` to another `https://` address. The default address is `https://raw.githubusercontent.com/cquintella/basicnext-book/main/en/21_keywords.md`.
* **Commands**:
  * `:BnFormat`: Formats and reindents the active buffer (aliases: `:BNFormat`, `:BasicNextFormat`).
  * `:BnKeywordManual`: Download Appendix A again.
  * `:BasicNextRun [args]`: Executes the current file with `bni run`.
  * `:BasicNextCheck [args]`: Checks the current file with `bni check`.

---

## Compiler and Quickfix (`:make`)

The plugin registers `bni` as the default compiler. Run `:make` to validate the active file against the frontend parser and type checker:

```vim
:make
```

Diagnostics populate the Quickfix list automatically. Use `:copen` to view errors and `:cnext` / `:cprev` to jump through diagnostics.

To compile with the native backend (`bnc`):

```vim
:compiler bnc
:make
```

---

## Language Server Protocol (`bni lsp`)

Basic Next includes a built-in LSP server invoked with `bni lsp`.

### vim-lsp

```vim
if executable('bni')
  au User lsp_setup call lsp#register_server({
      \ 'name': 'bni-lsp',
      \ 'cmd': {server_info->['bni', 'lsp']},
      \ 'whitelist': ['basicnext'],
      \ })
endif
```

### coc.nvim

Add to `coc-settings.json` (`:CocConfig`):

```json
{
  "languageserver": {
    "basicnext": {
      "command": "bni",
      "args": ["lsp"],
      "filetypes": ["basicnext"]
    }
  }
}
```

---

## Verification

Open any `.bn` file and verify:

```vim
:set filetype?
```

Expected output: `filetype=basicnext`.

---

## License

Mozilla Public License Version 2.0 (MPL-2.0). See [LICENSE](LICENSE) for details.
