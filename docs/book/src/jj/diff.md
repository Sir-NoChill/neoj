# Diff Module

**File:** `lua/neoj/lib/jj/diff.lua` (168 lines)
**Status:** 0% implemented (all functions raise errors)

## Purpose

Parses `jj diff` output into structured hunk data for rendering in the diff view and inline diffs in the status buffer.

## Key Insight

JJ uses the **same unified diff format as git**. This means most parsing logic can be copied directly from `lib/git/diff.lua` with minimal changes (primarily the command invocation).

## JJ Diff Output

```diff
Modified regular file lua/neoj/lib/jj/cli.lua:
   1    1: local jj = require("neoj.lib.jj")
   ...
  10     : -local old_line
      10 : +local new_line
   ...
```

With `--git` flag, output is identical to git's unified diff:

```diff
diff --git a/file.lua b/file.lua
--- a/file.lua
+++ b/file.lua
@@ -10,7 +10,7 @@
 context
-old line
+new line
 context
```

## Functions to Implement

### `parse_diff_stats(lines)`

Parse the summary line showing files changed, insertions, deletions:

```lua
-- "3 files changed, 12 insertions(+), 5 deletions(-)"
-- → { files = 3, insertions = 12, deletions = 5 }
```

**Reference:** Copy from `git/diff.lua:52-77`.

### `build_diff_header(lines, start_idx)`

Extract the diff header (everything before the first `@@` hunk marker):

```lua
-- Returns: { file_a, file_b, mode_info, ... }, next_index
```

**Reference:** Copy from `git/diff.lua:81-96`.

### `parse_diff_info(header)`

Extract file paths and change type from the header:

```lua
-- Returns: { path = "file.lua", type = "modified" }
```

**Reference:** Copy from `git/diff.lua:98-115`.

### `build_hunks(lines, start_idx)`

Parse `@@ -a,b +c,d @@` markers and build hunk objects:

```lua
-- Returns list of:
-- { header = "@@ -10,7 +10,7 @@", lines = {...}, ... }
```

**Reference:** Copy from `git/diff.lua:117-200`.

### `M.parse(raw_output)`

Main entry point: parse complete diff output into structured data.

### `M.build(revision, file_path)`

Build diff for a specific file in a specific revision:

```lua
function M.build(revision, file_path)
  local result = jj.cli.diff.git.revision(revision).files(file_path).call()
  return M.parse(result.stdout)
end
```

## Implementation Strategy

1. Start by copying the git diff parser wholesale
2. Change the command invocation from `git diff` to `jj diff --git`
3. Test with actual jj output to catch any format differences
4. The `--git` flag ensures output compatibility, making this the easiest module to implement
