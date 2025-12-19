# Milestone 7: Advanced Operations

**Goal:** Squash, rebase, abandon, edit, undo/redo, and discard operations.

**Depends on:** [M4](./m4-describe-and-new.md) (describe/new), [M3](./m3-log-and-recent.md) (log for selecting revisions)

**Unlocks:** M8 (feature-complete enough for cleanup)

---

## Tasks

### M7-T1: Implement discard/restore for files

**File:** `lua/neoj/buffers/status/actions.lua`
**Depends on:** M1-T5, M2-T5
**Unlocks:** Nothing

Discard changes to a file using `jj restore`:

```lua
function M.discard(self)
  local item = self:get_item_under_cursor()
  if item and item.name then
    local confirmed = input.get_permission("Discard changes to " .. item.name .. "?")
    if confirmed then
      jj.cli.restore.files(item.name).call()
      self:dispatch_refresh()
    end
  end
end
```

### M7-T2: Implement squash action

**File:** `lua/neoj/popups/squash/init.lua`, `actions.lua` (new files)
**Depends on:** M4-T1 (popup patterns established)
**Unlocks:** Nothing

Squash current change into parent:

```lua
-- Simple squash (fold @ into parent)
function actions.squash(popup)
  local revision = popup:get_option("revision")
  jj.cli.squash.revision(revision or "@").call()
end

-- Interactive squash (select which files to move)
function actions.squash_interactive(popup)
  jj.cli.squash.revision("@").interactive.call({ long = true })
end
```

### M7-T3: Adapt rebase popup for JJ

**File:** `lua/neoj/popups/rebase/init.lua`, `actions.lua`
**Depends on:** M3-T2 (log for selecting target revision)
**Unlocks:** Nothing

```lua
function actions.rebase(popup)
  local revision = popup:get_option("revision")
  local destination = popup:get_option("destination")
  jj.cli.rebase.revision(revision).destination(destination).call()
end
```

Key differences from git rebase:
- JJ rebase is non-interactive by default
- Conflicts are recorded, not blocking
- Can rebase individual changes or subtrees

### M7-T4: Implement abandon action

**File:** `lua/neoj/buffers/status/actions.lua` or new popup
**Depends on:** M1-T5
**Unlocks:** Nothing

Abandon the current change (discard it entirely):

```lua
function M.abandon(self)
  local confirmed = input.get_permission("Abandon current change?")
  if confirmed then
    jj.cli.abandon.call()
    self:dispatch_refresh()
  end
end
```

### M7-T5: Implement edit action (switch to different change)

**File:** `lua/neoj/buffers/status/actions.lua`
**Depends on:** M3-T2 (log for selecting which change to edit)
**Unlocks:** Nothing

Switch the working copy to a different change:

```lua
function M.edit(self)
  -- Use fuzzy finder to select a change from log
  local entries = jj.log.recent(50)
  local selection = FuzzyFinderBuffer.open(entries)
  if selection then
    jj.cli.edit.revision(selection.change_id).call()
    self:dispatch_refresh()
  end
end
```

### M7-T6: Implement undo/redo

**File:** `lua/neoj/buffers/status/actions.lua`
**Depends on:** Nothing
**Unlocks:** Nothing

Simple wrappers:

```lua
function M.undo(self)
  jj.cli.undo.call()
  self:dispatch_refresh()
end

function M.redo(self)
  jj.cli.redo.call()
  self:dispatch_refresh()
end
```

### M7-T7: Adapt reset popup for JJ

**File:** `lua/neoj/popups/reset/init.lua`, `actions.lua`
**Depends on:** Nothing
**Unlocks:** Nothing

Replace git reset with `jj restore`:

```lua
-- Restore entire working copy to parent
function actions.restore(popup)
  jj.cli.restore.call()
end

-- Restore specific file
function actions.restore_file(popup)
  local file = popup:get_option("file")
  jj.cli.restore.files(file).call()
end
```

---

## Verification

Test checklist:
- [ ] `x` on a file discards changes (with confirmation)
- [ ] Squash popup works (fold into parent)
- [ ] Rebase popup opens and executes
- [ ] Abandon with confirmation
- [ ] Edit switches to selected change
- [ ] Undo/redo work
- [ ] All operations trigger buffer refresh
