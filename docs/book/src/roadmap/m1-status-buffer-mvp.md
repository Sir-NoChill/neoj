# Milestone 1: Status Buffer MVP

**Goal:** `:Neoj` opens a buffer that shows the current change and lists modified files.

**Depends on:** Nothing (this is the starting point)

**Unlocks:** M2 (diff), M3 (log), M4 (describe), M5 (bookmarks)

---

## Tasks

### M1-T1: Implement `update_file()` in `status.lua`

**File:** `lua/neoj/lib/jj/status.lua:42-45`
**Depends on:** Nothing
**Unlocks:** M1-T3

Create a `StatusItem` from parsed jj status output. Reference `lib/git/status.lua:49-70`.

```lua
local function update_file(section, cwd, file, mode, name, original_name)
  local absolute_path = Path:new(cwd):joinpath(name):absolute()
  return {
    mode = mode,
    name = name,
    original_name = original_name,
    absolute_path = absolute_path,
    escaped_path = vim.fn.fnameescape(absolute_path),
    diff = nil,       -- populated lazily by diff module
    folded = true,
    hunks = nil,
    first = 0,
    last = 0,
  }
end
```

### M1-T2: Implement `item_collection()` in `status.lua`

**File:** `lua/neoj/lib/jj/status.lua:61-63`
**Depends on:** Nothing
**Unlocks:** M1-T3

Cache existing items for diff reuse during refresh. Reference `lib/git/status.lua:77-88`.

```lua
local function item_collection(state, section, filter)
  local dominated = Collection.new(function(item)
    return item.name
  end)
  for _, item in ipairs(state[section].items) do
    if filter and filter:accepts(section, item.name) then
      item.diff = nil  -- invalidate diff for filtered items
    end
    dominated:add(item)
  end
  return dominated
end
```

### M1-T3: Implement `update_status()` in `status.lua`

**File:** `lua/neoj/lib/jj/status.lua:96-108`
**Depends on:** M1-T1, M1-T2
**Unlocks:** M1-T4

Parse `jj status` output into `state.working_copy.items` and `state.untracked.items`.

Key parsing logic:
- Track which section we're in: "Working copy changes:" or "Untracked files:"
- Match lines: `^([MADR]) (.+)$` for working copy, `^(%S+)$` for untracked
- Handle renames: `^R (.+) → (.+)$`
- Create StatusItems via `update_file()`

### M1-T4: Wire `update_status()` into `repository.lua:refresh()`

**File:** `lua/neoj/lib/jj/repository.lua:171-174`
**Depends on:** M1-T3
**Unlocks:** M1-T5

Uncomment/add the `update_status` call in `Repo:refresh()`:

```lua
function Repo:refresh(opts)
  -- ... existing current_change code ...
  local success2, err2 = pcall(update_status, self, opts and opts.filter)
  if not success2 then
    logger.warn("[JJ REPO] Failed to update status: " .. tostring(err2))
  end
end
```

### M1-T5: Integrate JJ UI components into `status/ui.lua`

**File:** `lua/neoj/buffers/status/ui.lua` + `ui.jj.claude.lua`
**Depends on:** M1-T4
**Unlocks:** M1-T6

Follow the integration instructions in `ui.jj.claude.lua`:
1. Add JJ components (CURRENT_CHANGE, WORKING_COPY_SECTION, HINT_JJ) into `ui.lua`
2. Rename existing `M.Status` to `M.StatusGit`
3. Add `M.StatusJJ` for JJ rendering
4. Add routing function: if `state.current` exists → JJ, otherwise → git

For MVP, only these components are needed:
- `CURRENT_CHANGE` — always shown
- `WORKING_COPY_SECTION` — file list
- `HINT_JJ` — updated hint bar (no stage/unstage)

Skip BOOKMARKS_SECTION, RECENT_SECTION, GIT_REMOTE_SECTION for now.

### M1-T6: Fix entry point bugs in `neoj.lua`

**File:** `lua/neoj.lua`
**Depends on:** Nothing (can be done anytime)
**Unlocks:** Nothing (quality fix)

Three fixes:
1. **Line 118:** Remove `print(repo.workspace_root)` debug statement
2. **Line 166, 171:** Change "not a git repository" → "not a jj repository"
3. **Line 66:** Change `M.cli = M.lib.git.cli` → `M.cli = M.lib.jj.cli`

### M1-T7: Parse `is_empty` and `has_conflicts` in `current_change()`

**File:** `lua/neoj/lib/jj/status.lua:151-152`
**Depends on:** Nothing
**Unlocks:** Better UI display

Currently hardcoded to `false`. Options:
- Add `empty` and `conflict` keywords to the `jj_templates.current` template
- Parse the `jj status` header line which says "The working copy has no changes" or "There are unresolved conflicts"

---

## Verification

When M1 is complete:

```
:Neoj  →  Opens status buffer showing:

  Hint: x toggle | d discard | c commit | ? help

  @ qpvuntsm 0568c538 Implement feature

  Working copy changes (2)
    M  lua/neoj/lib/jj/status.lua
    A  lua/neoj/lib/jj/new_file.lua
```

Test checklist:
- [ ] `:Neoj` opens without errors in a jj repo
- [ ] Current change line shows change ID, commit ID, description
- [ ] Modified files are listed under "Working copy changes"
- [ ] Untracked files show in separate section (if any)
- [ ] `r` refreshes the buffer
- [ ] `q` closes the buffer
- [ ] No debug print statements in `:messages`
