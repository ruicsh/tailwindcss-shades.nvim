# tailwindcss-shades.nvim

A Neovim plugin to generate Tailwind CSS color palettes from a single hex color.
Inspired by [vscode-tailwindshades](https://github.com/bourhaouta/vscode-tailwindshades).

<img src="assets/screenshot.gif" />

## Features

- Generate full Tailwind CSS color palette (50-950) from a hex color.
- Generate CSS variables for the palette.
- Automatically names the color based on the closest Tailwind default color.
- Works on the word under cursor or visual selection.

## Installation

Use your favorite plugin manager. For example, with `packer.nvim`:

```lua
use 'ruicsh/tailwindcss-shades.nvim'
```

Or with `lazy.nvim`:

```lua
{
    'ruicsh/tailwindcss-shades.nvim',
    opts = {}
}
```

## Usage

For full documentation, run `:help tailwindcss-shades`.

### Commands

- `:TailwindShadesGenerate`: Generate the palette in Tailwind configuration format.
- `:TailwindShadesGenerateCSSVars`: Generate the palette as CSS variables.

### Keybindings (Example)

```lua
vim.keymap.set('n', '<leader>tg', '<cmd>TailwindShadesGenerate<cr>', { silent = true })
vim.keymap.set('v', '<leader>tg', '<cmd>TailwindShadesGenerate<cr>', { silent = true })
vim.keymap.set('n', '<leader>tc', '<cmd>TailwindShadesGenerateCSSVars<cr>', { silent = true })
```

## Credits

- [vscode-tailwindshades](https://github.com/bourhaouta/vscode-tailwindshades) for the original idea.
- [values.js](https://github.com/noeldelgado/Values.js/) for the logic of tints and shades.
