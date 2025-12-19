# Status Parsing

**File:** `lua/neoj/lib/jj/status.lua` (166 lines)
**Status:** ~30% implemented

## Purpose

Parses `jj status` output into structured data for the repository state and status buffer.

## JJ Status Output Format

```
Working copy changes:
M lua/neoj/lib/jj/cli.lua
A lua/neoj/lib/jj/status.lua
D old_file.lua
R old_name.lua → new_name.lua

Untracked files:
scratch.txt
notes.md

Working copy : qpvuntsm 0568c538 (no description set)
Parent commit: rlvkpnrz abc12345 Add initial jj support
```

Key sections:
- **Working copy changes** - Modified/added/deleted/renamed files
- **Untracked files** - Files not tracked by jj (rare - jj auto-tracks most files)
- **Footer** - Current change and parent info

## Implemented Functions

### `M.current_change()`

Retrieves information about the current change (`@` in jj):

```lua
function M.current_change()
  local config = require("neoj.config")
  local result = jj.cli.log
    .no_graph
    .revisions("@")
    .template(config.values.jj_templates.current)
    .call({ hidden = true, trim = true })

  -- Parses null-separated fields:
  -- change_id\0commit_id\0description
  local parts = vim.split(result.stdout[1], "\0")
  return {
    change_id = parts[1],
    commit_id = parts[2],
    description = parts[3] or "",
    is_empty = (parts[4] == "true"),     -- TODO: needs actual parsing
    has_conflicts = false,                -- TODO: hardcoded
  }
end
```

## Stub Functions (TODO)

### `update_file(section, root, existing, mode, name, orig_name)`

Create a `StatusItem` from a single line of jj status output:

```lua
-- Expected behavior:
-- Parse mode letter (M/A/D/R/?) into structured item
-- Construct absolute path from workspace root + relative path
-- Handle renames (old → new)
```

### `item_collection(items)`

Cache mechanism for reusing existing `StatusItem` objects during refresh, avoiding unnecessary re-creation.

### `update_status(state, opts)`

The main parsing function. Should:

1. Call `jj.cli.status.call({ hidden = true })`
2. Parse "Working copy changes:" section into `state.working_copy.items`
3. Parse "Untracked files:" section into `state.untracked.items`
4. Handle mode letters: `M` (modified), `A` (added), `D` (deleted), `R` (renamed)

### `M.register()`

Register a refresh callback for the status module.

## Implementation Notes

- JJ status output is simpler than git's porcelain format
- No staging area means only two sections: working copy + untracked
- Renames use the `→` character as separator
- Mode letters match git conventions (M/A/D/R)
- The `?` prefix for untracked files follows the same convention
