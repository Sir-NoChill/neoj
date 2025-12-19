# Milestone 4: Describe & New Change

**Goal:** Users can describe the current change and create new changes from the status buffer.

**Depends on:** [M1](./m1-status-buffer-mvp.md) (status buffer rendering), [M2](./m2-diff-and-files.md) (diff for context)

**Unlocks:** M6 (push requires described changes), M7 (squash, rebase build on this)

---

## Tasks

### M4-T1: Create describe popup definition

**File:** `lua/neoj/popups/describe/init.lua` (new file)
**Depends on:** Nothing
**Unlocks:** M4-T2

Create a new popup that replaces git's commit popup for JJ:

```lua
local p = require("neoj.lib.popup")

return p.builder()
  :name("describe")
  :switch("e", "no-edit", "Don't open editor", { enabled = false })
  :option("m", "message", "", "Description")
  :option("r", "revision", "@", "Revision to describe")
  :action("d", "Describe", actions.describe)
  :action("D", "Describe and new", actions.describe_and_new)
  :action("n", "New change", actions.new_change)
  :build()
```

### M4-T2: Implement describe actions

**File:** `lua/neoj/popups/describe/actions.lua` (new file)
**Depends on:** M4-T1
**Unlocks:** M4-T4

Three actions:

**`describe`** — Set description for current (or specified) change:
```lua
function M.describe(popup)
  local message = popup:get_option("message")
  local revision = popup:get_option("revision")
  if message and message ~= "" then
    jj.cli.describe.revision(revision).message(message).call()
  else
    jj.cli.describe.revision(revision).call({ long = true })  -- opens editor
  end
end
```

**`describe_and_new`** — Describe, then create a new empty change:
```lua
function M.describe_and_new(popup)
  M.describe(popup)
  jj.cli.new.call()
end
```

**`new_change`** — Create a new empty change (like `jj new`):
```lua
function M.new_change(popup)
  local message = popup:get_option("message")
  local cmd = jj.cli.new
  if message and message ~= "" then
    cmd = cmd.message(message)
  end
  cmd.call()
end
```

### M4-T3: Register describe popup in popup registry

**File:** `lua/neoj/popups/init.lua`
**Depends on:** M4-T1
**Unlocks:** M4-T4

Add to `mappings_table`:
```lua
["c"] = { "describe", "Describe" },  -- replaces commit for JJ
```

Or conditionally route: if JJ repo → describe popup, if git repo → commit popup.

### M4-T4: Wire describe action into status buffer keymaps

**File:** `lua/neoj/buffers/status/init.lua`
**Depends on:** M4-T2, M4-T3, M1-T5
**Unlocks:** Nothing

Ensure `c` keymap in the status buffer opens the describe popup instead of the commit popup when in a JJ repo.

### M4-T5: Adapt editor buffer for `jj describe`

**File:** `lua/neoj/buffers/editor/init.lua`
**Depends on:** M4-T2
**Unlocks:** Nothing

When `jj describe` is called without `-m` (opening an editor), the editor buffer should:
1. Show the current description as initial content
2. On save, pass the content to `jj describe -m <content>`
3. Handle the `JJ_EDITOR` or `EDITOR` environment variable

This may "just work" if jj is configured to use nvim as its editor, since `jj describe` without `-m` opens `$EDITOR`. The `long = true` call option handles PTY allocation.

### M4-T6: Implement `M.action()` dispatch for JJ in `neoj.lua`

**File:** `lua/neoj.lua:231-232`
**Depends on:** M4-T2
**Unlocks:** External keymap bindings

Replace `git.repo:dispatch_refresh` with JJ equivalent:

```lua
-- Currently:
git.repo:dispatch_refresh { source = "action", callback = action }
-- Should be:
jj.repo:dispatch_refresh { source = "action", callback = action }
```

This requires `dispatch_refresh` on the JJ repo object, which may need to be added to `repository.lua`.

---

## Verification

```
:Neoj  →  Press 'c':

  Describe
    Switches:
      [-e] --no-edit

    Options:
      -m  --message=
      -r  --revision= @

    Actions:
      d  Describe
      D  Describe and new
      n  New change

Press 'd' → opens editor with current description
Type message, save → description updated
Buffer refreshes to show new description
```

Test checklist:
- [ ] `c` opens describe popup (not commit popup)
- [ ] `-m` option sets description inline
- [ ] `d` action describes current change
- [ ] `D` action describes then creates new change
- [ ] `n` action creates new empty change
- [ ] Buffer refreshes after each action
- [ ] Editor opens correctly for long-form descriptions
