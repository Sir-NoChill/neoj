# Status Buffer

**Directory:** `lua/neoj/buffers/status/`
**Files:** `init.lua`, `ui.lua`, `actions.lua`, `ui.jj.claude.lua` (draft)

The status buffer is the primary interface - it's what users see when they run `:Neoj`.

## Current State

The status buffer is partially adapted for JJ. The original git-oriented components are still present in `ui.lua`, and a draft set of JJ-specific components exists in `ui.jj.claude.lua` (not yet integrated).

## Target Layout (JJ)

```
Current change: qpvuntsm 0568c538
  (no description set)

Working copy changes (3)
  M  lua/neoj/lib/jj/cli.lua
  A  lua/neoj/lib/jj/status.lua
  D  old_file.lua

Untracked files (1)
  ?  scratch.txt

Recent changes
  @  qpvuntsm 0568c538 (no description)
  o  rlvkpnrz abc12345 Add initial jj support
  o  wvuyspvk def67890 Initial commit
```

### Differences from Git Status

| Git (Neogit) | JJ (Neoj) |
|--------------|-----------|
| HEAD branch + remote tracking | Current change ID + commit ID |
| Staged changes section | *Does not exist* |
| Unstaged changes section | Working copy changes (single section) |
| Untracked files | Untracked files (rare in JJ) |
| Recent commits | Recent changes |
| Stashes section | *Does not exist* |

## Draft JJ Components

The file `ui.jj.claude.lua` contains ready-to-integrate components:

### CURRENT_CHANGE

Displays the `@` change with status indicators:

```lua
local function CURRENT_CHANGE(state)
  return col {
    row {
      text("Current change: ", { highlight = "NeojSectionTitle" }),
      text(state.current.change_id or "unknown", { highlight = "NeojChangeId" }),
      text(" "),
      text(state.current.commit_id or "", { highlight = "NeojCommitId" }),
    },
    row {
      text("  "),
      text(state.current.description or "(no description set)"),
    },
    -- Empty/conflict indicators
  }
end
```

### WORKING_COPY_SECTION

Single file list (no staging):

```lua
local function WORKING_COPY_SECTION(state)
  -- Renders state.working_copy.items as a foldable section
  -- Each item shows: mode letter, file path
  -- Supports expand to show inline diff
end
```

### BOOKMARKS_SECTION

Bookmark list with tracking info:

```lua
local function BOOKMARKS_SECTION(state)
  -- Renders state.bookmarks.items
  -- Shows: name, change_id, tracking status
  -- Highlights current bookmark (pointing to @)
end
```

## Integration Plan

To integrate the draft components into `ui.lua`:

1. Add the JJ components after the existing git components
2. Rename `M.Status` to `M.StatusGit`
3. Add `M.StatusJJ` using the new components
4. Create a routing function that selects git vs JJ rendering based on repository type

## Status Buffer Actions

`actions.lua` contains action implementations for status buffer keymaps. Currently git-oriented (~1500 lines). Key actions needing JJ equivalents:

| Keymap | Git Action | JJ Equivalent |
|--------|-----------|---------------|
| `c` | Commit popup | Describe popup |
| `s` | Stage file | *N/A* (no staging) |
| `u` | Unstage file | *N/A* |
| `d` | Show diff | `jj diff` for file |
| `<Enter>` | Open file / expand | Same |
| `r` | Refresh | Same |
| `q` | Quit | Same |
| `x` | Discard changes | `jj restore` for file |
| `p` | Push popup | `jj git push` |
| `F` | Pull/fetch popup | `jj git fetch` |
