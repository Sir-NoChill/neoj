# Testing

## Test Infrastructure

### Lua Unit Tests

Located in `tests/specs/neoj/lib/jj/`. Uses Plenary's test harness (Busted-style syntax).

```bash
# Run all tests
make test

# Run specific test file
TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neoj/lib/jj/cli_spec.lua make test
```

### Test Files

| File | Tests | Status |
|------|-------|--------|
| `cli_spec.lua` | CLI builder, workspace_root, is_jj_repo | Passing |
| `repository_spec.lua` | Singleton, create, refresh | Partially passing |
| `status_spec.lua` | current_change, update_status | Partially passing |
| `log_spec.lua` | Log entry parsing, list, recent | All pending (TODO stubs) |
| `diff_spec.lua` | Diff parsing | All pending (TODO stubs) |
| `bookmark_spec.lua` | Bookmark operations | All pending (TODO stubs) |

### Test Harness

`tests/util/jj_harness.lua` provides the `in_prepared_jj_repo()` helper:

```lua
local jj_harness = require("tests.util.jj_harness")

describe("my feature", function()
  jj_harness.in_prepared_jj_repo(function()
    it("should do something", function()
      -- Test runs inside a temporary jj repository
      -- Workspace is set up with initial commit
      local result = jj.cli.status.call({ hidden = true })
      assert.is_not_nil(result)
    end)
  end)
end)
```

The harness:
1. Creates a temporary directory
2. Initializes a jj repository (`jj git init`)
3. Creates some initial files and commits
4. Runs your test
5. Cleans up the temporary directory

### Git Harness

`tests/util/git_harness.lua` provides the same pattern for git repositories. Used by inherited tests that haven't been migrated yet.

## Writing Tests

### Test Structure

```lua
local jj = require("neoj.lib.jj")
local jj_harness = require("tests.util.jj_harness")

describe("jj.status", function()
  describe("current_change", function()
    jj_harness.in_prepared_jj_repo(function()
      it("returns change_id and commit_id", function()
        local result = jj.status.current_change()
        assert.is_not_nil(result.change_id)
        assert.is_not_nil(result.commit_id)
        assert.is_string(result.change_id)
      end)

      it("includes description", function()
        -- Describe the current change first
        jj.cli.describe.message("Test description").call()
        local result = jj.status.current_change()
        assert.equals("Test description", result.description)
      end)
    end)
  end)
end)
```

### Assertions

Plenary/Busted assertions:

```lua
assert.equals(expected, actual)
assert.is_true(value)
assert.is_not_nil(value)
assert.is_string(value)
assert.is_table(value)
assert.has_error(function() ... end)
assert.same(expected_table, actual_table)  -- deep equality
```

## Linting & Formatting

```bash
# Run all linters
make lint

# Format code
make format

# Type checking
make typecheck
```

### Tools

| Tool | Purpose | Config |
|------|---------|--------|
| selene | Lua linting | `selene/` directory |
| stylua | Lua formatting | `.stylua.toml` |
| typos | Spelling check | `.typos.toml` |
| llscheck | Type checking | `.luarc.json` |

## E2E Tests

RSpec-based end-to-end tests in `spec/`. These test full Neovim integration but are currently git-oriented and haven't been adapted for JJ.

```bash
make specs  # Run e2e tests (Ruby/RSpec)
```

## CI

Pre-push hooks via `lefthook` run: rubocop, selene, stylua, typos, llscheck.
