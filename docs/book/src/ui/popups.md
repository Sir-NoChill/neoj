# Popup System

**Directory:** `lua/neoj/popups/`

Popups are interactive menus that let users configure and execute VCS commands. They appear as floating windows with switches, options, and action keybindings.

## Popup Structure

Each popup has two files:

- **`init.lua`** - Defines switches, options, and action bindings
- **`actions.lua`** - Implements the actual commands

## Current Popups

| Popup | Keymap | JJ Equivalent | Status |
|-------|--------|---------------|--------|
| `commit` | `c` | `describe` / `new` | Needs adaptation |
| `branch` | `b` | `bookmark` | Needs adaptation |
| `push` | `p` | `jj git push` | Needs adaptation |
| `pull` | `F` | `jj git fetch` | Needs adaptation |
| `fetch` | `f` | `jj git fetch` | Needs adaptation |
| `rebase` | `r` | `jj rebase` | Needs adaptation |
| `merge` | `m` | `jj new A B` (merge) | Needs adaptation |
| `diff` | `d` | `jj diff` | Needs adaptation |
| `log` | `l` | `jj log` | Needs adaptation |
| `reset` | `X` | `jj restore` / `jj undo` | Needs adaptation |
| `revert` | `V` | `jj backout` | Needs adaptation |
| `tag` | `t` | `jj tag` (limited) | Needs adaptation |
| `remote` | `M` | `jj git remote` | Needs adaptation |
| `stash` | `z` | **Remove** (no stash in JJ) |  |
| `worktree` | `W` | **Remove** (not in JJ) |  |
| `bisect` | `B` | **Remove** (not in JJ) |  |
| `help` | `?` | Keep as-is | Shared |

## Popup Builder API

```lua
local p = require("neoj.lib.popup")

return p.builder()
  :name("describe")
  :switch("e", "no-edit", "Don't open editor", { enabled = true })
  :option("m", "message", "", "Description message")
  :option("r", "revision", "@", "Revision to describe")
  :action("d", "Describe", actions.describe)
  :action("D", "Describe and new", actions.describe_and_new)
  :build()
```

### Elements

- **Switches** (`-e`, `--no-edit`): Boolean toggles shown with `[-]` or `[X]`
- **Options** (`-m`, `--message`): Values the user can edit inline
- **Config**: Git/JJ config values that can be modified
- **Actions**: Keybindings that execute commands with current switches/options

## New Popups for JJ

Some JJ operations don't map to existing popups:

### Describe Popup (replaces Commit)

```
Describe
  Switches:
    [-e] --no-edit   Don't open editor

  Options:
    -m  --message=   Description
    -r  --revision=  @ (revision to describe)

  Actions:
    d  Describe
    D  Describe and create new change
```

### New Change Popup

```
New Change
  Options:
    -m  --message=   Description for new change
    -r  --revision=  @ (parent revision)

  Actions:
    n  Create new change
    N  Create new change and edit
```

### Squash Popup

```
Squash
  Options:
    -r  --revision=  @ (revision to squash into parent)

  Actions:
    s  Squash into parent
    S  Squash with interactive selection
```

## Registration

Popups are registered in `lua/neoj/popups/init.lua` via `mappings_table`. This table maps keystrokes to popup constructors and is used by the status buffer and help popup.
