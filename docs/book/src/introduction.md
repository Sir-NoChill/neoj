# Neoj

**Neoj** is a [Jujutsu (jj)](https://martinvonz.github.io/jj/) interface for Neovim, forked from [Neogit](https://github.com/NeogitOrg/neogit) (a Magit-inspired git interface). The project replaces git operations with jj equivalents while preserving Neogit's proven UI architecture.

## Why Neoj?

Jujutsu is a modern version control system that uses git as a storage backend but offers a radically simpler mental model:

- **No staging area** - the working copy *is* the commit
- **Immutable changes** - every change gets a persistent ID that survives rebases
- **Automatic conflict resolution tracking** - conflicts are first-class citizens
- **Bookmarks instead of branches** - refs that don't auto-advance

Neoj brings the interactive, keyboard-driven workflow of Magit/Neogit to jj users.

## Current Status

The project is in **early development**. The JJ CLI builder is complete and the repository state skeleton is in place. Status parsing, log, diff, and bookmark modules have scaffolding with TODO stubs. See [Current Progress](./migration/progress.md) for details.

## Requirements

- Neovim 0.10+
- [Jujutsu (jj)](https://martinvonz.github.io/jj/) installed and on PATH
- [plenary.nvim](https://github.com/nvim-lua/plenary.nvim)

## Quick Start

```lua
-- lazy.nvim
{
  "your-user/neoj",
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
    require("neoj").setup({
      jj_executable = "jj",  -- default
    })
  end,
}
```

Open the status buffer with `:Neoj` from within a jj repository.
