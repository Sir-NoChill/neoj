# Neoj

A [Jujutsu (jj)](https://martinvonz.github.io/jj/) interface for [Neovim](https://neovim.io), inspired by [Magit](https://magit.vc).

Forked from [Neogit](https://github.com/NeogitOrg/neogit).

## Features

- Interactive status buffer showing current change, bookmarks, working copy, and recent history
- Inline diff viewing with fold/expand
- Describe popup for setting change descriptions
- Bookmark management (create, delete, move, rename)
- Squash, abandon, undo/redo operations
- Push/fetch via `jj git push` / `jj git fetch`
- File navigation and opening from status buffer
- Keyboard-driven workflow with popup menus

## Requirements

- Neovim 0.10+
- [Jujutsu (jj)](https://martinvonz.github.io/jj/) installed and on PATH
- [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) (required)
- [diffview.nvim](https://github.com/sindrets/diffview.nvim) (optional)

## Installation

### [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "your-user/neoj",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "sindrets/diffview.nvim",        -- optional
    "nvim-telescope/telescope.nvim", -- optional (picker)
  },
  cmd = "Neoj",
  keys = {
    { "<leader>jj", "<cmd>Neoj<cr>", desc = "Neoj status" },
  },
  config = function()
    require("neoj").setup()
  end,
}
```

## Usage

Open the status buffer:

```vim
:Neoj                " Open status buffer in a new tab
:Neoj cwd=<path>     " Open for a specific directory
:Neoj kind=split     " Open in a split
```

### Status Buffer

The status buffer shows the current state of your JJ repository:

```
Current: abc12345 qpvuntsm Implement feature

Bookmarks
* main qpvuntsm -> @git

Working copy changes (2)
  Modified  src/main.lua
  Added     src/new.lua

Recent changes
@ qpvuntsm abc1234 Implement feature (main)
  rlvkpnrz f2c4a11 Add login form
  xyz12345 abc1234 Initial commit
```

### Keymaps

| Key | Action |
|-----|--------|
| `j`/`k` | Navigate |
| `<Tab>` | Toggle fold (expand file to show diff) |
| `<Enter>` | Open file |
| `q` | Close |
| `r` | Refresh |
| `c` | Describe popup |
| `k` | Bookmark popup |
| `s` | Squash popup |
| `p` | Push popup |
| `f` | Fetch popup |
| `x` | Discard changes |
| `y` | Yank (copy change ID or filename) |
| `?` | Help |

### Describe Workflow

JJ doesn't have git's `add` + `commit` flow. Instead:

1. Edit files (changes are automatically tracked)
2. Press `c` to open the describe popup
3. Press `d` to describe the current change (set its message)
4. Press `D` to describe and create a new change (`jj describe` + `jj new`)

### Bookmarks

JJ bookmarks replace git branches but don't auto-advance:

1. Press `k` to open the bookmark popup
2. `c` to create, `d` to delete, `m` to move, `r` to rename

## Configuration

```lua
require("neoj").setup({
  -- Path to jj executable
  jj_executable = "jj",

  -- Window kind for status buffer
  kind = "tab",  -- "tab", "split", "vsplit", "floating"

  -- JJ template strings (advanced)
  jj_templates = {
    log = [[...]],
    current = [[...]],
    show = [[builtin:format_detailed]],
  },
})
```

See `:help neoj` for full documentation.

## Key Differences from Neogit

| Neogit (git) | Neoj (jj) |
|--------------|-----------|
| Staged + Unstaged sections | Single "Working copy changes" section |
| `git add` + `git commit` | `jj describe` + `jj new` |
| Branches (auto-advance) | Bookmarks (explicit move) |
| Commit popup | Describe popup |
| Stash popup | Not needed (changes live in working copy) |
| `git push` | `jj git push` |

## Development

```sh
make test       # Run Lua tests
make lint       # Run linters
make format     # Format with stylua
make typecheck  # Type checking
```

See the [development book](docs/book/) for architecture documentation.

## License

MIT
