# Repository State

**File:** `lua/neoj/lib/jj/repository.lua` (229 lines)
**Status:** Skeleton complete, refresh partially implemented

## Purpose

The repository module maintains a centralized state object for the current JJ workspace. All buffer views and actions read from this state rather than calling `jj` directly.

## State Structure

```lua
---@class NeojRepoState
{
  workspace_root = "/path/to/repo",     -- Absolute path
  jj_dir = "/path/to/repo/.jj",        -- .jj directory

  current = {                           -- The @ change
    change_id = "qpvuntsm",            -- Persistent ID (survives rebases)
    commit_id = "0568c538",            -- Git-compatible hash
    description = "Add feature",        -- Commit message
    is_empty = false,                   -- No file modifications?
    has_conflicts = false,              -- Unresolved conflicts?
  },

  bookmarks = { items = {} },           -- Bookmark refs
  working_copy = { items = {} },        -- Modified/added/deleted files
  untracked = { items = {} },           -- Untracked files
  recent = { items = {} },             -- Recent changes for log
  git_remote = nil,                     -- Optional git remote tracking
}
```

### Key Difference from Git

There is **no `staged` field**. JJ has no staging area - the working copy *is* the commit. This fundamentally simplifies the state model compared to Neogit's git repository state.

## API

### `Repo.create(cwd)`

Creates a new state instance:
1. Detects workspace root via `jj.cli.workspace_root(cwd)`
2. Initializes empty state structure
3. Caches by workspace root

### `Repo.instance(dir)`

Returns the cached instance for a directory, creating one if needed. Resolves subdirectories to their workspace root before checking the cache.

Falls back to searching upward for a `.jj` directory if the CLI detection fails.

### `Repo:refresh(opts)`

Updates the state by calling parsing functions:

```lua
function Repo:refresh(opts)
  local status = require("neoj.lib.jj.status")
  local result = status.current_change()
  if result then
    self.current.change_id = result.change_id
    self.current.commit_id = result.commit_id
    self.current.description = result.description
    self.current.is_empty = result.is_empty
    self.current.has_conflicts = result.has_conflicts
  end
  -- TODO: status.update_status(self, opts)
  -- TODO: status.update_bookmarks(self)
  -- TODO: status.update_recent(self)
end
```

Currently only populates the `current` field. Working copy, bookmarks, and recent changes need implementation.

### `Repo.reset()`

Clears the instance cache. Called after operations that change the workspace root or when the user explicitly resets state.

### `Repo:jj_path(...)`

Helper to construct paths within the `.jj/` directory:

```lua
repo:jj_path("store", "commits")
-- → Path("/path/to/repo/.jj/store/commits")
```

## Caching Strategy

The cache is keyed by **normalized workspace root**, not by input directory. This means:

```lua
Repo.instance("/repo/src/lib")  -- creates for /repo
Repo.instance("/repo/tests")    -- returns same instance
Repo.instance("/other-repo")    -- creates separate instance
```

## What Needs Implementation

1. **Working copy population** - Call `jj status`, parse file list into `working_copy.items`
2. **Bookmark population** - Call `jj bookmark list`, parse into `bookmarks.items`
3. **Recent changes** - Call `jj log` with limit, parse into `recent.items`
4. **Git remote tracking** - Detect upstream, compute ahead/behind
5. **Conflict detection** - Parse `has_conflicts` from jj output (currently hardcoded to `false`)
