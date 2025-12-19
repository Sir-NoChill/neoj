# Milestone 5: Bookmarks

**Goal:** Status buffer shows bookmarks. Users can create, move, delete, and rename bookmarks.

**Depends on:** [M1](./m1-status-buffer-mvp.md) (status buffer), [M3](./m3-log-and-recent.md) (log entries show bookmarks)

**Unlocks:** M6 (push targets bookmarks)

---

## Tasks

### M5-T1: Implement `parse_bookmarks()` in `bookmark.lua`

**File:** `lua/neoj/lib/jj/bookmark.lua:21-29`
**Depends on:** Nothing
**Unlocks:** M5-T2, M5-T3

Parse `jj bookmark list --all` output:

```lua
local function parse_bookmarks(output)
  local bookmarks = {}
  for _, line in ipairs(output) do
    local name, change_id, commit_id, desc = line:match("^(%S+):%s+(%S+)%s+(%S+)%s*(.*)")
    if name then
      table.insert(bookmarks, {
        name = name,
        change_id = change_id,
        commit_id = commit_id,
        description = desc ~= "" and desc or nil,
      })
    end
  end
  return bookmarks
end
```

Note: tracking info appears on indented lines below the bookmark. Handle these as sub-entries.

### M5-T2: Implement `M.get_all_bookmarks()` and `M.get_bookmark_info()`

**File:** `lua/neoj/lib/jj/bookmark.lua:37-56`
**Depends on:** M5-T1
**Unlocks:** M5-T5

```lua
function M.get_all_bookmarks()
  local result = jj.cli.bookmark.list.call({ hidden = true })
  if result.code ~= 0 then return {} end
  local parsed = parse_bookmarks(result.stdout)
  return vim.tbl_map(function(b) return b.name end, parsed)
end

function M.get_bookmark_info()
  local result = jj.cli.bookmark.list.call({ hidden = true })
  if result.code ~= 0 then return {} end
  return parse_bookmarks(result.stdout)
end
```

### M5-T3: Implement CRUD operations

**File:** `lua/neoj/lib/jj/bookmark.lua:70-198`
**Depends on:** M5-T1
**Unlocks:** M5-T4

These are straightforward CLI wrappers:

| Function | Implementation |
|----------|---------------|
| `M.create(name, rev)` | `jj.cli.bookmark.create.args(name).revision(rev or "@").call()` |
| `M.delete(name)` | `jj.cli.bookmark.delete.args(name).call()` |
| `M.move(name, rev)` | `jj.cli.bookmark.move.args(name).to(rev).call()` |
| `M.set(name, rev)` | `jj.cli.bookmark.set.args(name).revision(rev or "@").call()` |
| `M.rename(old, new)` | `jj.cli.bookmark.rename.args(old, new).call()` |
| `M.track(name, remote)` | `jj.cli.bookmark.track.args(name.."@"..remote).call()` |
| `M.untrack(name, remote)` | `jj.cli.bookmark.untrack.args(name.."@"..remote).call()` |

### M5-T4: Implement `M.current()` in `bookmark.lua`

**File:** `lua/neoj/lib/jj/bookmark.lua:189-198`
**Depends on:** M5-T2
**Unlocks:** M5-T5

Find bookmarks pointing to `@`:

```lua
function M.current()
  local all = M.get_bookmark_info()
  local current_id = jj.status.current_change().change_id
  local results = {}
  for _, b in ipairs(all) do
    if b.change_id == current_id then
      table.insert(results, b.name)
    end
  end
  return results
end
```

### M5-T5: Wire bookmarks into `repository.lua:refresh()`

**File:** `lua/neoj/lib/jj/repository.lua`
**Depends on:** M5-T2, M1-T4
**Unlocks:** M5-T6

Add to `Repo:refresh()`:

```lua
local bookmark = require("neoj.lib.jj.bookmark")
local bmarks = bookmark.get_bookmark_info()
self.bookmarks.items = vim.tbl_map(function(b)
  return {
    name = b.name,
    change_id = b.change_id,
    commit_id = b.commit_id,
    is_current = b.change_id == self.current.change_id,
    is_remote = b.name:find("@") ~= nil,
    tracking = nil,  -- parse from indented lines later
  }
end, bmarks)
```

### M5-T6: Add BOOKMARKS_SECTION to status buffer UI

**File:** `lua/neoj/buffers/status/ui.lua`
**Depends on:** M5-T5, M1-T5
**Unlocks:** M5-T7

Add the `BOOKMARKS_SECTION` component from `ui.jj.claude.lua` to `M.StatusJJ()`.

### M5-T7: Create bookmark popup

**File:** `lua/neoj/popups/bookmark/init.lua`, `actions.lua` (new files)
**Depends on:** M5-T3
**Unlocks:** Nothing

Replace git's branch popup with a bookmark popup:

```
Bookmark
  Options:
    -r  --revision= @

  Actions:
    c  Create
    d  Delete
    m  Move to revision
    r  Rename
    t  Track remote
    u  Untrack remote
```

---

## Verification

```
:Neoj  →

  @ qpvuntsm 0568c538 Implement feature

  Bookmarks
  * main qpvuntsm -> origin/main
    feature xyz12345

  Working copy changes (2)
  ...
```

Test checklist:
- [ ] Bookmarks section shows in status buffer
- [ ] Current bookmark indicated with `*`
- [ ] Remote tracking shown with `→`
- [ ] Bookmark popup opens with `b`
- [ ] Create, delete, move, rename operations work
- [ ] Buffer refreshes after bookmark operations
