# Milestone 2: Diff & File Operations

**Goal:** Expanding a file in the status buffer shows its diff. Files can be opened in a buffer.

**Depends on:** [M1](./m1-status-buffer-mvp.md) (status buffer must render files)

**Unlocks:** M4 (describe needs diff context for meaningful workflow)

---

## Tasks

### M2-T1: Copy `parse_diff_stats()` from git to jj

**File:** `lua/neoj/lib/jj/diff.lua:47-52`
**Depends on:** Nothing
**Unlocks:** M2-T4

Copy `lib/git/diff.lua:52-77` verbatim. JJ uses the same unified diff format.

### M2-T2: Copy `build_diff_header()` from git to jj

**File:** `lua/neoj/lib/jj/diff.lua:67-71`
**Depends on:** Nothing
**Unlocks:** M2-T4

Copy `lib/git/diff.lua:81-96` verbatim. Scans lines until first `@@` marker.

### M2-T3: Copy `build_hunks()` from git to jj

**File:** `lua/neoj/lib/jj/diff.lua:99-104`
**Depends on:** Nothing
**Unlocks:** M2-T4

Copy `lib/git/diff.lua:161-220` verbatim. Parses `@@ -a,b +c,d @@` markers.

Also copy:
- `build_file()` (git/diff.lua:101-113) — extract file path from header
- `build_kind()` (git/diff.lua:117-134) — determine diff kind (modified/renamed/new/deleted)
- `build_lines()` (git/diff.lua:139-151) — extract lines after header
- `hunk_hash()` (git/diff.lua:155-157) — hash hunk content

### M2-T4: Implement `M.parse()` in `diff.lua`

**File:** `lua/neoj/lib/jj/diff.lua:129-134`
**Depends on:** M2-T1, M2-T2, M2-T3
**Unlocks:** M2-T5

Assemble the pieces. Copy `parse_diff()` from `git/diff.lua:225-246`:

```lua
function M.parse(raw_diff, raw_stats)
  local header, start_idx = build_diff_header(raw_diff)
  local lines = build_lines(raw_diff, start_idx)
  local hunks = build_hunks(lines)
  local kind, info = build_kind(header)
  local file = build_file(header, kind)
  local stats = parse_diff_stats(raw_stats or {})
  -- ... same as git version
end
```

### M2-T5: Implement `M.build()` in `diff.lua`

**File:** `lua/neoj/lib/jj/diff.lua:152-165`
**Depends on:** M2-T4, M1-T1 (StatusItem structure)
**Unlocks:** M2-T6

Build diff for a StatusItem. Key difference from git: no `--cached` flag.

```lua
function M.build(section, item)
  if section == "working_copy" then
    -- jj diff -r @ --git -- <file>
    local result = jj.cli.diff.revision("@").git.files(item.name)
      .call({ hidden = true })
    item.diff = M.parse(result.stdout, {})
  elseif section == "untracked" then
    -- For untracked: diff against empty (same as git)
    local result = jj.cli.diff.no_index
      .files("/dev/null", item.name)
      .call({ hidden = true, ignore_error = true })
    item.diff = M.parse(result.stdout, {})
  end
end
```

### M2-T6: Wire diff loading into status buffer file expand

**File:** `lua/neoj/buffers/status/ui.lua`, `actions.lua`
**Depends on:** M2-T5, M1-T5 (UI integration)
**Unlocks:** Nothing

When a file in the status buffer is expanded (toggled), load its diff lazily. The existing `SectionItemFile` component from git already supports this pattern via metatable `__index` on the diff field. Reuse this for JJ items.

### M2-T7: Wire "open file" action for status buffer

**File:** `lua/neoj/buffers/status/actions.lua`
**Depends on:** M1-T5
**Unlocks:** Nothing

When `<Enter>` is pressed on a file in the status buffer, open that file in a new buffer. This already works for git items; ensure the same code path works with JJ `StatusItem` structure.

---

## Verification

```
:Neoj  →  Navigate to a file, press toggle key:

  Working copy changes (2)
  ▸ M  lua/neoj/lib/jj/status.lua        ← collapsed
  ▾ A  lua/neoj/lib/jj/new_file.lua      ← expanded
    @@ -0,0 +1,5 @@
    +local M = {}
    +function M.hello()
    +  return "world"
    +end
    +return M
```

Test checklist:
- [ ] Toggling a file shows its diff inline
- [ ] Diff highlights additions/deletions correctly
- [ ] `<Enter>` on a file opens it in a buffer
- [ ] Multiple files can be expanded simultaneously
- [ ] Refreshing preserves fold state
