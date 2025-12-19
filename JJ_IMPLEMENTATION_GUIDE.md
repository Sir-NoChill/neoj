# JJ Implementation Guide - Actionable TODOs

This document provides a structured implementation plan for completing the JJ migration. All template files have been created with specific TODOs marked with `error("TODO: ...")`.

## Files Created

All template files are in `lua/neogit/lib/jj/`:

1. ✅ **cli.lua** - Complete (no TODOs)
2. 📝 **jj.lua** - Entry point (no TODOs, just structure)
3. 📝 **status.lua** - 4 TODOs
4. 📝 **repository.lua** - 4 TODOs
5. 📝 **diff.lua** - 6 TODOs
6. 📝 **log.lua** - 6 TODOs
7. 📝 **bookmark.lua** - 12 TODOs

**Total: 32 TODOs across 5 files**

## MVP Priority Order

Implement in this exact order for fastest path to working MVP:

### Phase 1: Core Infrastructure (Day 1-2)

#### 1. Update config.lua
**File**: `lua/neogit/config.lua`
**TODOs**:
- [ ] Add `jj_executable = "jj"` to M.values
- [ ] Add `get_jj_executable()` function
- [ ] Add `jj_auto_new = true` config option
- [ ] Add `jj_templates` table:
  ```lua
  jj_templates = {
    log = [[change_id.short() ++ "\0" ++ commit_id.short() ++ "\0" ++ ...]],
    current = [[change_id.short() ++ "\0" ++ commit_id.short() ++ "\0" ++ description]],
  }
  ```

**Reference**: See JJ_TEMPLATES_AND_CONFIG.md for template strings

#### 2. repository.lua - Create state structure
**File**: `lua/neogit/lib/jj/repository.lua`
**TODOs** (in order):
1. [ ] `create()` - Create repository state structure
2. [ ] `instance()` - Singleton pattern
3. [ ] `refresh()` - Call module refresh functions
4. [ ] `reset()` - Clear cache (simple)

**Key Implementation Notes**:
- Start with minimal state: `workspace_root`, `jj_dir`, `head`, `working_copy`, `untracked`
- `head` has: `change_id`, `commit_id`, `description`
- No `staged` (JJ has no staging area!)
- Use `jj.cli.workspace_root()` to get root
- `refresh()` just calls `status.update_status()` for MVP

### Phase 2: Status Parsing (Day 3-4)

#### 3. status.lua - Parse jj status output
**File**: `lua/neogit/lib/jj/status.lua`
**TODOs** (in order):
1. [ ] `update_file()` - Create StatusItem from mode/name/path
2. [ ] `item_collection()` - Cache items for diff reuse
3. [ ] `update_status()` - **CRITICAL** - Parse jj status output
4. [ ] `current_change()` - Get @ change info using jj log

**Critical: update_status() parsing**:

```lua
-- Call jj status
local result = jj.cli.status.call({ hidden = true })

-- Parse sections
local in_working_copy = false
local in_untracked = false

for _, line in ipairs(result.stdout) do
  if line:match("^Working copy changes:") then
    in_working_copy = true
    in_untracked = false
  elseif line:match("^Untracked files:") then
    in_working_copy = false
    in_untracked = true
  elseif in_working_copy then
    -- Parse: "M path/to/file"
    local mode, path = line:match("^([MADR]) (.+)$")
    if mode then
      local item = update_file("working_copy", state.workspace_root, nil, mode, path)
      table.insert(state.working_copy.items, item)
    end
    -- Handle renames: "R old → new"
    local old, new = line:match("^R (.+) → (.+)$")
    if old then
      local item = update_file("working_copy", state.workspace_root, nil, "R", new, old)
      table.insert(state.working_copy.items, item)
    end
  elseif in_untracked then
    -- Parse: "? path/to/file"
    local path = line:match("^%? (.+)$")
    if path then
      local item = update_file("untracked", state.workspace_root, nil, "?", path)
      table.insert(state.untracked.items, item)
    end
  end
end
```

**Reference**: JJ_TEMPLATES_AND_CONFIG.md "For Status Parsing"

### Phase 3: Diff Support (Day 5-6)

#### 4. diff.lua - Reuse git's diff parser
**File**: `lua/neogit/lib/jj/diff.lua`
**TODOs** (in order):
1. [ ] `parse_diff_stats()` - Copy from git/diff.lua:52-77
2. [ ] `build_diff_header()` - Copy from git/diff.lua:81-96
3. [ ] `parse_diff_info()` - Copy from git/diff.lua:98-115
4. [ ] `build_hunks()` - Copy from git/diff.lua:117-200
5. [ ] `M.parse()` - Copy from git/diff.lua:202-264
6. [ ] `M.build()` - **CRITICAL** - Call jj diff and parse

**Critical: M.build() implementation**:

```lua
function M.build(section, item)
  local result

  if section == "working_copy" then
    -- Diff for modified files: jj diff -r @ -- <file>
    result = jj.cli.diff.revision("@").files(item.name).call({ hidden = true })
  elseif section == "untracked" then
    -- Untracked files: show full file as additions
    -- Use: jj diff --from root() --to @ -- <file>
    result = jj.cli.diff.from("root()").to("@").files(item.name).call({ hidden = true })
  end

  if result.code == 0 then
    item.diff = M.parse(result.stdout, {})
  end
end
```

**Key Point**: JJ uses identical unified diff format to git, so parsing functions can be copied directly!

### Phase 4: Log Support (Day 7-8)

#### 5. log.lua - Parse templated log output
**File**: `lua/neogit/lib/jj/log.lua`
**TODOs** (in order):
1. [ ] `parse_log_entry()` - Parse null-separated template output
2. [ ] `M.list()` - **CRITICAL** - Get log with template
3. [ ] `M.parse()` - Decide if needed (probably not for MVP)
4. [ ] `M.recent()` - Get recent changes (wraps M.list)
5. [ ] `M.for_range()` - Get log for revset
6. [ ] `M.register()` - Register refresh (optional)

**Critical: parse_log_entry() implementation**:

```lua
local function parse_log_entry(line)
  local parts = vim.split(line, "\0", { plain = true })

  return {
    change_id = parts[1],
    commit_id = parts[2],
    message = parts[3] or "",
    description = { parts[3] or "" },
    bookmarks = vim.split(parts[4] or "", " ", { plain = true }),
    subject = parts[3] or "",
    abbreviated_commit = parts[1], -- Already short from template
    abbreviated_change = parts[2],
  }
end
```

**Critical: M.list() implementation**:

```lua
function M.list(opts)
  opts = opts or {}
  local revset = opts.revset or "::@"
  local limit = opts.limit or 100
  local template = config.values.jj_templates.log

  local result = jj.cli.log
    .revisions(revset)
    .template(template)
    .limit(limit)
    .call({ hidden = true })

  if result.code ~= 0 then
    return {}
  end

  local entries = {}
  for _, line in ipairs(result.stdout) do
    if line ~= "" then
      table.insert(entries, parse_log_entry(line))
    end
  end

  return entries
end
```

### Phase 5: Bookmark Support (Phase 3 - Week 5-6)

#### 6. bookmark.lua - Bookmark management
**File**: `lua/neogit/lib/jj/bookmark.lua`
**TODOs** (12 total, implement as needed):

Priority order:
1. [ ] `parse_bookmarks()` - Parse jj bookmark list
2. [ ] `M.get_all_bookmarks()` - List bookmark names
3. [ ] `M.get_bookmark_info()` - Full bookmark info
4. [ ] `M.current()` - Get current bookmark (tricky!)
5. [ ] `M.create()` - Create bookmark
6. [ ] `M.delete()` - Delete bookmark
7. [ ] `M.set()` - Set/update bookmark
8. [ ] `M.move()` - Move bookmark
9. [ ] `M.rename()` - Rename bookmark
10. [ ] `M.track()` - Track remote bookmark
11. [ ] `M.untrack()` - Untrack remote
12. [ ] Register function (if needed)

**Note**: These are for Phase 3, not MVP. Can defer.

## Testing Strategy

### Prerequisites

Before running tests, ensure you have:

1. **jj CLI installed**: `jj --version` should work
2. **Plenary test harness**: Already a dependency of Neogit
3. **Git configured**: JJ uses git backend (`jj git init --colocate`)

### Running Tests

```bash
# Run all JJ tests
make test

# Run specific test file
TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/cli_spec.lua make test

# Run specific test module
TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/status_spec.lua make test

# Run all JJ module tests at once
TEMP_DIR=$TEMP_DIR TEST_FILES="tests/specs/neogit/lib/jj/*.lua" make test
```

### Test Files Created

Comprehensive test suite mirroring git test structure:

#### 1. Test Harness Utility
**File**: `tests/util/jj_harness.lua` (~290 lines)

Provides helper functions for test setup:

```lua
local jj_harness = require("tests.util.jj_harness")

-- Setup functions
jj_harness.setup_jj_repo(suffix)                    -- Basic jj repo
jj_harness.setup_jj_repo_with_content(suffix)       -- With initial files
jj_harness.setup_jj_repo_with_bookmarks()           -- With bookmarks
jj_harness.setup_jj_repo_with_changes()             -- With modified files

-- Test wrappers
jj_harness.in_prepared_jj_repo(callback)            -- Run test in prepared repo
jj_harness.in_clean_jj_repo(callback)               -- Run test in clean repo

-- Query functions
jj_harness.get_current_change_id()                  -- Get @ change_id
jj_harness.get_current_commit_id()                  -- Get @ commit_id
jj_harness.get_current_description()                -- Get @ description
jj_harness.get_bookmarks()                          -- List all bookmarks
jj_harness.get_jj_status()                          -- Get status output
jj_harness.get_jj_log(revset, limit)                -- Get log output
jj_harness.get_jj_diff(file)                        -- Get diff output

-- File operations
jj_harness.write_file(path, content)                -- Create file
jj_harness.modify_file(path, content)               -- Modify file
jj_harness.delete_file(path)                        -- Delete file

-- JJ operations
jj_harness.describe_change(message)                 -- Describe current change
jj_harness.new_change(message)                      -- Create new change
jj_harness.create_bookmark(name, revset)            -- Create bookmark
jj_harness.move_bookmark(name, revset)              -- Move bookmark
jj_harness.delete_bookmark(name)                    -- Delete bookmark
```

#### 2. CLI Builder Tests
**File**: `tests/specs/neogit/lib/jj/cli_spec.lua` (~410 lines)

**Status**: ✅ Fully functional (cli.lua is complete)

Tests cover:
- Workspace root detection (3 tests)
- .jj directory detection (2 tests)
- Repository detection (2 tests)
- Status command (2 tests)
- Diff command (3 tests) - revision, file filtering, ranges
- Describe command (2 tests)
- Log command (3 tests) - with templates, limits
- Show command (1 test)
- New command (2 tests)
- Bookmark commands (4 tests) - create, list, delete, move
- Builder pattern chaining (3 tests)
- Git interop (1 test)
- Error handling (1 test)
- Config command (2 tests)
- Root command (1 test)

**Run now to verify CLI builder**:
```bash
TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/cli_spec.lua make test
```

#### 3. Status Module Tests
**File**: `tests/specs/neogit/lib/jj/status_spec.lua` (~198 lines)

**Status**: 📝 TDD Specifications (tests commented with TODO)

Test specifications for:
- `current_change()` function (3 tests)
- `update_status()` function (5 tests)
  - Modified files parsing
  - Added files parsing
  - Deleted files parsing
  - Untracked files handling
  - Multiple file changes
- `update_file()` helper (2 tests)
- Item collection caching (2 tests)

**Usage**: Uncomment tests as you implement each function in status.lua

Example test:
```lua
it(
  "parses modified files",
  in_prepared_jj_repo(function(root_dir)
    local state = {
      workspace_root = root_dir,
      working_copy = { items = {} },
      untracked = { items = {} },
    }
    jj_harness.modify_file(root_dir .. "/init.lua", "-- modified content")

    -- TODO: Uncomment when update_status is implemented
    -- jj_status.update_status(state, require("neogit.lib.item_filter").create())

    -- assert.equals(1, #state.working_copy.items)
    -- assert.equals("M", state.working_copy.items[1].mode)
    -- assert.equals("init.lua", state.working_copy.items[1].name)
  end)
)
```

#### 4. Log Module Tests
**File**: `tests/specs/neogit/lib/jj/log_spec.lua` (~190 lines)

**Status**: 📝 TDD Specifications

Test specifications for:
- `list()` function (7 tests)
  - Returns array of CommitLogEntry
  - Required fields validation
  - Limit parameter
  - Custom revsets
  - Bookmark parsing
  - Changes with no bookmarks
  - Template from config
- `recent()` function (2 tests)
- `for_range()` function (2 tests)
- `parse_log_entry()` internal function (3 tests)

#### 5. Diff Module Tests
**File**: `tests/specs/neogit/lib/jj/diff_spec.lua` (~168 lines)

**Status**: 📝 TDD Specifications

Test specifications for:
- `parse()` function (3 tests)
  - Unified diff output parsing
  - Diff stats extraction
  - Hunk line ranges
- `build()` function (4 tests)
  - Working copy diffs
  - Specific file diffs
  - Untracked files
  - Deleted files
- Format compatibility (2 tests)
  - Unified diff format markers
  - Git diff parser compatibility

#### 6. Repository Module Tests
**File**: `tests/specs/neogit/lib/jj/repository_spec.lua` (~165 lines)

**Status**: 📝 TDD Specifications

Test specifications for:
- `instance()` singleton (1 test)
- `create()` initialization (2 tests)
- `refresh()` state updates (4 tests)
- `reset()` cache clearing (1 test)
- State structure validation (3 tests)
- Integration with status/log modules (2 tests)
- Change ID vs Commit ID behavior (2 tests)
- Error handling (1 test)

#### 7. Bookmark Module Tests
**File**: `tests/specs/neogit/lib/jj/bookmark_spec.lua` (~210 lines)

**Status**: 📝 TDD Specifications (Phase 3, optional)

Test specifications for:
- `parse_bookmarks()` (4 tests)
- `get_local_bookmarks()` (2 tests)
- `get_all_bookmarks()` (1 test)
- `create()` (2 tests)
- `delete()` (2 tests)
- `move()` (2 tests)
- `rename()` (1 test)
- `exists()` (2 tests)
- `is_tracking()` (1 test)
- `get_tracking_remote()` (1 test)
- Bookmark behavior vs git branches (1 test)
- Git remote integration (1 test)

### Test-Driven Development Workflow

Use this workflow for implementing each module:

1. **Start with one test**:
   ```bash
   # Pick a module to implement (e.g., status.lua)
   nvim lua/neogit/lib/jj/status.lua
   ```

2. **Read the test specification**:
   ```bash
   nvim tests/specs/neogit/lib/jj/status_spec.lua
   ```

3. **Uncomment one test**:
   - Pick the simplest test first (usually first in the file)
   - Uncomment the implementation code
   - Keep assertions commented initially

4. **Run the test** (it will fail):
   ```bash
   TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/status_spec.lua make test
   ```

5. **Implement the minimum code** to make it pass:
   - Remove the `error("TODO: ...")` from the function
   - Add implementation
   - Reference the git/ equivalent if needed

6. **Uncomment assertions** and run again:
   - Assertions should pass if implementation is correct

7. **Repeat** for next function/test

8. **Run all tests** after completing a module:
   ```bash
   TEMP_DIR=$TEMP_DIR TEST_FILES="tests/specs/neogit/lib/jj/*.lua" make test
   ```

### Example TDD Session

```bash
# 1. Start with status.lua
cd /path/to/neogit

# 2. Open files side-by-side
nvim -O lua/neogit/lib/jj/status.lua tests/specs/neogit/lib/jj/status_spec.lua

# 3. In status_spec.lua, uncomment first test for current_change()
# 4. In status.lua, implement current_change()

# 5. Run test
TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/status_spec.lua make test

# 6. Fix issues, re-run until green
# 7. Move to next test
```

### Test Structure Pattern

All tests follow this pattern:

```lua
describe("module name", function()
  describe("function_name", function()
    it(
      "does something specific",
      in_prepared_jj_repo(function(root_dir)
        -- Arrange: Setup test data
        local state = { ... }
        jj_harness.modify_file(...)

        -- Act: Call function under test
        -- TODO: Uncomment when implemented
        -- module.function(state)

        -- Assert: Verify behavior
        -- assert.equals(expected, actual)
      end)
    )
  end)
end)
```

### Common Test Patterns

#### Testing parsing functions:
```lua
it("parses output correctly", in_prepared_jj_repo(function()
  local output = jj_harness.get_jj_status()
  -- TODO: local parsed = module.parse(output)
  -- assert.is_not_nil(parsed)
end))
```

#### Testing with file operations:
```lua
it("handles file changes", in_prepared_jj_repo(function(root_dir)
  jj_harness.modify_file(root_dir .. "/file.lua", "content")
  -- TODO: test implementation
end))
```

#### Testing with multiple changes:
```lua
it("handles multiple operations", in_prepared_jj_repo(function(root_dir)
  for i = 1, 5 do
    jj_harness.write_file(root_dir .. "/file" .. i .. ".txt", "content")
    jj_harness.describe_change("Change " .. i)
    jj_harness.new_change()
  end
  -- TODO: test implementation
end))
```

### Debugging Failed Tests

If tests fail:

1. **Check jj is installed**:
   ```bash
   which jj
   jj --version
   ```

2. **Run test with verbose output**:
   ```bash
   TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/cli_spec.lua make test 2>&1 | less
   ```

3. **Check temporary repo manually**:
   ```lua
   -- Add to test:
   print("Repo dir:", root_dir)
   vim.fn.getchar() -- Pause to inspect
   ```

4. **Verify jj command works**:
   ```bash
   cd /tmp/neogit-test-*
   jj status
   jj log
   ```

5. **Check error messages**:
   - Look for "TODO: ..." errors (function not implemented)
   - Look for assertion failures (implementation bug)
   - Look for jj CLI errors (command syntax issue)

### Test Coverage Summary

| Module | Test File | Lines | Status | Tests |
|--------|-----------|-------|--------|-------|
| cli.lua | cli_spec.lua | ~410 | ✅ Complete | 32 tests |
| status.lua | status_spec.lua | ~198 | 📝 TDD Specs | 14 tests |
| log.lua | log_spec.lua | ~190 | 📝 TDD Specs | 14 tests |
| diff.lua | diff_spec.lua | ~168 | 📝 TDD Specs | 9 tests |
| repository.lua | repository_spec.lua | ~165 | 📝 TDD Specs | 16 tests |
| bookmark.lua | bookmark_spec.lua | ~210 | 📝 TDD Specs | 20 tests |
| **Total** | | **~1,341** | | **105 tests** |

Plus test harness utility (~290 lines)

### Recommended Testing Order

Follow implementation phases:

1. **Phase 1** - Start here:
   ```bash
   TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/repository_spec.lua make test
   ```

2. **Phase 2** - Status parsing:
   ```bash
   TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/status_spec.lua make test
   ```

3. **Phase 3** - Diff support:
   ```bash
   TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/diff_spec.lua make test
   ```

4. **Phase 4** - Log support:
   ```bash
   TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/log_spec.lua make test
   ```

5. **Phase 5** (optional) - Bookmarks:
   ```bash
   TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neogit/lib/jj/bookmark_spec.lua make test
   ```

## Common Pitfalls & Solutions

### 1. Null Separators in Templates
**Problem**: Descriptions can contain spaces
**Solution**: Use `\0` (null) separator in templates, split with `vim.split(line, "\0", { plain = true })`

### 2. No Staging Area
**Problem**: Git has staged/unstaged, JJ doesn't
**Solution**: Use single `working_copy` section instead of `staged` + `unstaged`

### 3. Change IDs vs Commit IDs
**Problem**: JJ has both change_id and commit_id
**Solution**: Store and display both. Use change_id for user-facing, commit_id for git interop

### 4. Bookmark Semantics
**Problem**: Bookmarks don't auto-advance like git branches
**Solution**: Document clearly. `jj new` creates new change without moving bookmark

### 5. Diff Format Compatibility
**Win**: JJ uses identical unified diff format to git
**Solution**: Copy diff parsing code directly from git/diff.lua

## Verification Checklist

After implementing each phase, verify:

### Phase 1 ✓
- [ ] `require("neogit.lib.jj.repository").create()` returns state structure
- [ ] State has `workspace_root`, `jj_dir`, `head`, `working_copy`, `untracked`
- [ ] Can call `jj.repo.workspace_root` and get path

### Phase 2 ✓
- [ ] Create jj repo, modify file, call status
- [ ] `state.working_copy.items` contains modified file
- [ ] Item has correct mode (M/A/D/R)
- [ ] `current_change()` returns change_id, commit_id, description

### Phase 3 ✓
- [ ] Call `jj.diff.build("working_copy", item)`
- [ ] `item.diff` is populated
- [ ] Diff has hunks with correct line numbers
- [ ] Can view diff in buffer

### Phase 4 ✓
- [ ] Call `jj.log.list({ limit = 10 })`
- [ ] Returns array of CommitLogEntry
- [ ] Each entry has change_id, commit_id, message
- [ ] Bookmarks array is populated correctly

### Phase 5 ✓
- [ ] `jj.bookmark.get_all_bookmarks()` returns bookmark names
- [ ] Can create bookmark with `jj.bookmark.create("test")`
- [ ] Can move bookmark with `jj.bookmark.move("test", "@-")`

## Quick Reference: Git → JJ Mappings

For implementation reference:

| Git File | JJ File | Key Differences |
|----------|---------|-----------------|
| git/cli.lua | jj/cli.lua | ✅ Complete - simpler flags |
| git/status.lua | jj/status.lua | No staged/unstaged split |
| git/repository.lua | jj/repository.lua | Simpler state (no stash, sequencer) |
| git/diff.lua | jj/diff.lua | Identical format - copy parsing! |
| git/log.lua | jj/log.lua | Use templates, not raw parsing |
| git/branch.lua | jj/bookmark.lua | Bookmarks don't auto-advance |

## Files NOT Needed for MVP

These git files don't have JJ equivalents for MVP:

- ❌ `index.lua` - No staging area
- ❌ `stash.lua` - Use undo/op log instead
- ❌ `sequencer.lua` - Git-specific state
- ❌ `worktree.lua` - Not applicable
- ❌ `bisect.lua` - Not in jj yet
- ❌ `refs.lua` - Different model
- ❌ `hooks.lua` - Different system

## Next Steps After Templates

Once all TODOs are implemented:

1. **Update main entry point** (`lua/neogit.lua`)
   - Change `.git` detection to `.jj`
   - Call `jj.repo.workspace_root()` instead of `git.repo.worktree_root()`

2. **Update status buffer** (`lua/neogit/buffers/status/`)
   - Remove "Staged" section from UI
   - Rename "Unstaged" to "Working Copy"
   - Update keymaps (remove s/u for stage/unstage)

3. **Update commit editor** (`lua/neogit/buffers/editor/`)
   - Call `jj.cli.describe.message(msg)` instead of `git commit`
   - Optionally call `jj.cli.new()` after describe

4. **Test end-to-end**
   - Create jj repo
   - Open Neogit
   - View status
   - View diffs
   - Describe change
   - Verify in jj log

## Estimated Effort

Based on TODO complexity:

- **Phase 1** (Config + Repository): 4-6 hours
- **Phase 2** (Status): 6-8 hours (parsing is tricky)
- **Phase 3** (Diff): 4-6 hours (mostly copying)
- **Phase 4** (Log): 4-6 hours (template parsing)
- **Phase 5** (Bookmarks): 8-10 hours (12 functions)

**Total MVP (Phases 1-4)**: ~20-26 hours
**With Bookmarks (Phase 5)**: ~28-36 hours

## Getting Help

If stuck on a TODO:

1. **Check references**: Each TODO has git/ file reference
2. **Read JJ_TEMPLATES_AND_CONFIG.md**: Has parsing examples
3. **Test incrementally**: Use test harness after each function
4. **Check JJ docs**: https://docs.jj-vcs.dev/latest/cli-reference/

## Success Criteria

You'll know you're done when:

1. ✅ Can open Neogit in jj repository
2. ✅ Status shows working copy changes
3. ✅ Can view diffs of files
4. ✅ Can describe change (commit message)
5. ✅ Log shows recent changes
6. ✅ No errors in `:messages`

Good luck! The structure is all there - just fill in the TODOs! 🚀
