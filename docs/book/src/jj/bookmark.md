# Bookmark Module

**File:** `lua/neoj/lib/jj/bookmark.lua` (201 lines)
**Status:** 0% implemented (all functions raise errors)

## Purpose

Manages JJ bookmarks, which are the equivalent of git branches but with important behavioral differences.

## Git Branches vs JJ Bookmarks

| Concept | Git | JJ |
|---------|-----|-----|
| Name | Branch | Bookmark |
| Auto-advance on commit? | Yes | No |
| Points to | Latest commit | Specific change |
| Move with `new`? | Yes | No (must explicitly move) |
| Remote tracking | `origin/main` tracking branch | `main@origin` remote bookmark |

Bookmarks are explicit pointers. When you create a new change with `jj new`, bookmarks stay where they are. You must explicitly `jj bookmark move` to update them.

## JJ Bookmark List Output

```
main: qpvuntsm 0568c538 Initial commit
  @origin (ahead by 2 commits): rlvkpnrz abc12345
feature: wvuyspvk def67890 Work in progress
  (not tracked)
```

## Functions to Implement

### `parse_bookmarks(output)`

Parse `jj bookmark list --all` output into structured items:

```lua
-- Returns list of:
-- {
--   name = "main",
--   change_id = "qpvuntsm",
--   commit_id = "0568c538",
--   description = "Initial commit",
--   is_current = true,        -- points to @ change
--   is_remote = false,
--   tracking = "origin/main", -- or nil
--   ahead = 2,                -- ahead of remote
--   behind = 0,               -- behind remote
-- }
```

### CRUD Operations

| Function | JJ Command | Description |
|----------|------------|-------------|
| `M.create(name, rev)` | `jj bookmark create <name> -r <rev>` | Create a bookmark |
| `M.delete(name)` | `jj bookmark delete <name>` | Delete a bookmark |
| `M.move(name, rev)` | `jj bookmark move <name> --to <rev>` | Move bookmark to revision |
| `M.set(name, rev)` | `jj bookmark set <name> -r <rev>` | Set (create or move) |
| `M.rename(old, new)` | `jj bookmark rename <old> <new>` | Rename a bookmark |
| `M.track(name)` | `jj bookmark track <name>@<remote>` | Track remote bookmark |
| `M.untrack(name)` | `jj bookmark untrack <name>@<remote>` | Untrack remote |

### Query Functions

| Function | Description |
|----------|-------------|
| `M.get_all_bookmarks()` | List all bookmark names |
| `M.get_bookmark_info(name)` | Get details for one bookmark |
| `M.current()` | Get bookmarks pointing to `@` |

## Implementation Notes

- `jj bookmark list --all` shows both local and remote bookmarks
- Bookmark names can technically contain most characters but conventionally use `kebab-case`
- The concept of "current bookmark" is different from git - multiple bookmarks can point to `@`
- Remote bookmarks use `name@remote` syntax (e.g., `main@origin`)
- Tracking relationships are shown in the list output as indented lines
