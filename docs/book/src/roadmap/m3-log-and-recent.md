# Milestone 3: Log & Recent Changes

**Goal:** The status buffer shows a "Recent changes" section. A basic log view exists.

**Depends on:** [M1](./m1-status-buffer-mvp.md) (status buffer must be rendering)

**Unlocks:** M5 (bookmarks appear in log entries), M7 (advanced operations reference log)

---

## Tasks

### M3-T1: Implement `parse_log_entry()` in `log.lua`

**File:** `lua/neoj/lib/jj/log.lua:38-56`
**Depends on:** Nothing
**Unlocks:** M3-T2

Parse a single null-separated log line:

```lua
local function parse_log_entry(line)
  local parts = vim.split(line, "\0", { plain = true, trimempty = false })
  return {
    change_id = parts[1] and vim.trim(parts[1]) or nil,
    commit_id = parts[2] and vim.trim(parts[2]) or nil,
    message = parts[3] and vim.trim(parts[3]) or "(no description)",
    description = { parts[3] and vim.trim(parts[3]) or "(no description)" },
    bookmarks = parts[4] and vim.split(vim.trim(parts[4]), " ", { trimempty = true }) or {},
    subject = parts[3] and vim.trim(parts[3]) or "(no description)",
    abbreviated_commit = parts[2] and vim.trim(parts[2]) or nil,
    abbreviated_change = parts[1] and vim.trim(parts[1]) or nil,
  }
end
```

### M3-T2: Implement `M.list()` in `log.lua`

**File:** `lua/neoj/lib/jj/log.lua:79-92`
**Depends on:** M3-T1
**Unlocks:** M3-T3, M3-T4

```lua
function M.list(opts)
  opts = opts or {}
  local revset = opts.revset or "::@"
  local limit = opts.limit or 100
  local template = opts.template or config.values.jj_templates.log

  local cmd = jj.cli.log.no_graph.revisions(revset).template(template)
  if limit then cmd = cmd.limit(limit) end
  local result = cmd.call({ hidden = true, trim = true })

  if result.code ~= 0 then return {} end

  local entries = {}
  for _, line in ipairs(result.stdout) do
    if line ~= "" then
      table.insert(entries, parse_log_entry(line))
    end
  end
  return entries
end
```

### M3-T3: Implement `M.recent()` in `log.lua`

**File:** `lua/neoj/lib/jj/log.lua:124-129`
**Depends on:** M3-T2
**Unlocks:** M3-T5

Thin wrapper:

```lua
function M.recent(limit)
  return M.list({ revset = "::@", limit = limit or 10 })
end
```

### M3-T4: Implement `M.for_range()` in `log.lua`

**File:** `lua/neoj/lib/jj/log.lua:145-149`
**Depends on:** M3-T2
**Unlocks:** Log view buffer

```lua
function M.for_range(range, limit)
  return M.list({ revset = range, limit = limit })
end
```

### M3-T5: Wire `recent()` into `repository.lua:refresh()`

**File:** `lua/neoj/lib/jj/repository.lua:171-174`
**Depends on:** M3-T3, M1-T4 (refresh already calling update_status)
**Unlocks:** M3-T6

Add to `Repo:refresh()`:

```lua
local log = require("neoj.lib.jj.log")
local recent = log.recent(10)
self.recent.items = vim.tbl_map(function(entry)
  return {
    change_id = entry.change_id,
    commit_id = entry.commit_id,
    description = entry.message,
    bookmarks = entry.bookmarks,
    is_current = entry.change_id == self.current.change_id,
  }
end, recent)
```

### M3-T6: Add RECENT_SECTION to status buffer UI

**File:** `lua/neoj/buffers/status/ui.lua`
**Depends on:** M3-T5, M1-T5 (UI integration done)
**Unlocks:** Nothing

Add the `RECENT_SECTION` component from `ui.jj.claude.lua` to `M.StatusJJ()`. It was deferred in M1 for simplicity.

### M3-T7: Decide on `M.parse()` — keep or remove

**File:** `lua/neoj/lib/jj/log.lua:105-111`
**Depends on:** M3-T2
**Unlocks:** Nothing

If `M.list()` covers all use cases, remove `M.parse()` and its TODO. If the log view buffer needs raw output parsing, implement as a thin wrapper.

---

## Verification

```
:Neoj  →  Status buffer now shows:

  @ qpvuntsm 0568c538 Implement feature

  Working copy changes (2)
    M  status.lua
    A  new_file.lua

  Recent changes
  @ qpvuntsm 0568c53 Implement feature (main)
    rlvkpnrz f2c4a11 Add login form
    xyz12345 abc1234 Initial commit
```

Test checklist:
- [ ] "Recent changes" section appears in status buffer
- [ ] Current change marked with `@` indicator
- [ ] Bookmarks shown inline (if any)
- [ ] Section is foldable
- [ ] Refreshing updates the recent list
