# Milestone 6: Remote Operations

**Goal:** Push and fetch operations via `jj git push` and `jj git fetch`.

**Depends on:** [M5](./m5-bookmarks.md) (push targets bookmarks), [M4](./m4-describe-and-new.md) (changes must be described before pushing)

**Unlocks:** M8 (full workflow is now possible)

---

## Tasks

### M6-T1: Adapt push popup for JJ

**File:** `lua/neoj/popups/push/init.lua`, `actions.lua`
**Depends on:** M5-T3 (bookmark operations for selecting what to push)
**Unlocks:** Nothing

Replace `git push` with `jj git push`:

```lua
function actions.push(popup)
  local bookmark = popup:get_option("bookmark")
  local cmd = jj.cli.git.push
  if bookmark then
    cmd = cmd.args("--bookmark", bookmark)
  end
  cmd.call({ long = true })
end
```

Key differences from git push:
- `jj git push` pushes all tracked bookmarks by default
- `--bookmark <name>` pushes specific bookmark
- `--change <revset>` creates/pushes bookmark for a change
- No force push equivalent (jj handles divergence differently)

### M6-T2: Adapt fetch popup for JJ

**File:** `lua/neoj/popups/fetch/init.lua`, `actions.lua`
**Depends on:** Nothing
**Unlocks:** Nothing

Replace `git fetch` with `jj git fetch`:

```lua
function actions.fetch(popup)
  local remote = popup:get_option("remote")
  local cmd = jj.cli.git.fetch
  if remote then
    cmd = cmd.args("--remote", remote)
  end
  cmd.call({ long = true })
end
```

### M6-T3: Add git remote tracking to repository state

**File:** `lua/neoj/lib/jj/repository.lua`
**Depends on:** M5-T5 (bookmarks populated)
**Unlocks:** M6-T4

Populate `state.git_remote` during refresh:

```lua
-- Compare local bookmark to remote bookmark to compute ahead/behind
-- e.g., main vs main@origin
local function compute_remote_tracking(bookmarks)
  -- Find pairs of local + remote bookmarks
  -- Use jj log to count changes between them
end
```

### M6-T4: Add GIT_REMOTE_SECTION to status buffer UI

**File:** `lua/neoj/buffers/status/ui.lua`
**Depends on:** M6-T3, M1-T5
**Unlocks:** Nothing

Add the `GIT_REMOTE_SECTION` component from `ui.jj.claude.lua` to `M.StatusJJ()`. Shows upstream tracking, ahead/behind counts.

### M6-T5: Register push/fetch keymaps in status buffer

**File:** `lua/neoj/buffers/status/init.lua`
**Depends on:** M6-T1, M6-T2
**Unlocks:** Nothing

Ensure `p` (push) and `f`/`F` (fetch) keymaps in the status buffer route to the adapted popups.

---

## Verification

```
:Neoj  →

  @ qpvuntsm 0568c538 Implement feature

  Git remote: origin/main
    3 ahead, 0 behind

  ...

Press 'p' → Push popup
Press 'f' → Fetch popup
```

Test checklist:
- [ ] `p` opens push popup with JJ options
- [ ] Push sends bookmarks to remote
- [ ] `f` opens fetch popup
- [ ] Fetch updates remote bookmarks
- [ ] Git remote section shows ahead/behind
- [ ] Buffer refreshes after push/fetch
