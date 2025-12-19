# Buffer Views

Buffer views are the user-facing windows in Neoj. Each view is a Neovim buffer with custom rendering, keymaps, and lifecycle management.

## Buffer Types

| Buffer | Directory | Purpose | JJ Status |
|--------|-----------|---------|-----------|
| Status | `buffers/status/` | Main interface - shows repo state | Partially adapted |
| Commit View | `buffers/commit_view/` | Show change details | Needs adaptation |
| Log View | `buffers/log_view/` | Change history with graph | Needs adaptation |
| Diff | `buffers/diff/` | File diff viewer | Needs adaptation |
| Editor | `buffers/editor/` | Commit message / describe editor | Needs adaptation |
| Refs View | `buffers/refs_view/` | References (bookmarks) view | Needs adaptation |
| Reflog View | `buffers/reflog_view/` | Operation log | May not apply to JJ |
| Stash List | `buffers/stash_list_view/` | Git stash list | **Remove** (no stash in JJ) |
| Commit Select | `buffers/commit_select_view/` | Change picker | Needs adaptation |
| Rebase Editor | `buffers/rebase_editor/` | Interactive rebase | Needs adaptation |
| Process | `buffers/process/` | Command output | Shared (no changes) |
| Fuzzy Finder | `buffers/fuzzy_finder.lua` | Search interface | Shared (no changes) |
| Command History | `buffers/git_command_history.lua` | Command log | Rename to jj |

## File Convention

Each buffer directory contains:

```
buffers/{name}/
├── init.lua      # Buffer lifecycle, keymaps, actions
├── ui.lua        # Component tree rendering
└── actions.lua   # (optional) Complex action implementations
```

## Buffer Lifecycle

```lua
-- 1. Create instance
local buf = StatusBuffer.new(config, root, cwd)

-- 2. Open (creates Neovim buffer, sets keymaps)
buf:open("tab")  -- or "split", "vsplit", "float"

-- 3. Render (builds component tree, writes to buffer)
buf:render()  -- calls ui.lua to build components

-- 4. Refresh (re-fetch state, re-render)
buf:refresh()  -- repo:refresh() then render()

-- 5. Close
buf:close()
```

## Shared Utilities

`buffers/common.lua` provides shared functions used across buffer types:

- File diff rendering
- Hunk navigation
- Fold management
- Yankable item support (copy change IDs, file paths)

## Buffers to Remove for JJ

These git-specific buffers have no JJ equivalent:

- `stash_list_view/` - JJ has no stash concept (use `jj undo` instead)
- `reflog_view/` - JJ has `jj op log` but with different semantics
