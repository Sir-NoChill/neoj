# CLI Builder

**File:** `lua/neoj/lib/jj/cli.lua` (903 lines)
**Status:** Complete

The CLI builder is the foundation of the JJ backend. It constructs and executes `jj` commands using a chainable fluent interface, mirroring the pattern from Neogit's `git/cli.lua`.

## Command Types

### MVP Commands (Implemented)

| Command | Class | Purpose |
|---------|-------|---------|
| `status` | `JJCommandStatus` | Show working copy status |
| `diff` | `JJCommandDiff` | Show file differences |
| `describe` | `JJCommandDescribe` | Set change description |
| `log` | `JJCommandLog` | Show change history |
| `show` | `JJCommandShow` | Show change details |
| `new` | `JJCommandNew` | Create new change |
| `bookmark` | `JJCommandBookmark` | Manage bookmarks |

### Phase 2+ Commands

| Command | Purpose |
|---------|---------|
| `squash` | Squash changes between revisions |
| `rebase` | Rebase changes |
| `abandon` | Abandon a change |
| `edit` | Edit a different change |
| `undo` / `redo` | Undo/redo operations |
| `git fetch` / `git push` | Git remote operations |
| `config` | Read/write jj config |
| `root` | Get workspace root |

## Usage Examples

```lua
local jj = require("neoj.lib.jj")

-- Simple status check
local result = jj.cli.status.call({ hidden = true })

-- Log with template
jj.cli.log
  .no_graph
  .revisions("@")
  .template([[change_id.short() ++ "\0" ++ commit_id.short()]])
  .call({ hidden = true, trim = true })

-- Describe a change
jj.cli.describe
  .revision("@")
  .message("Fix bug in status parsing")
  .call()

-- Diff with options
jj.cli.diff.summary.revision("@").call({ hidden = true })

-- Create new change
jj.cli.new.message("Start new feature").call()

-- Bookmark operations
jj.cli.bookmark.create.args("feature-branch").call()
```

## Call Options

The `.call(opts)` method accepts:

| Option | Type | Description |
|--------|------|-------------|
| `hidden` | boolean | Don't show command in UI |
| `trim` | boolean | Remove blank lines from output |
| `remove_ansi` | boolean | Strip ANSI escape codes |
| `await` | boolean | Run synchronously |
| `long` | boolean | Long-running command (opens editor, etc.) |
| `pty` | boolean | Run in pseudo-terminal |
| `on_error` | function | Custom error handler |

## Utility Functions

```lua
-- Find workspace root from any subdirectory
jj.cli.workspace_root(dir)  -- returns string path

-- Get .jj directory path
jj.cli.jj_dir(dir)  -- returns string path

-- Check if directory is inside a jj repository
jj.cli.is_jj_repo(dir)  -- returns boolean
```

## Execution

Commands execute via two paths:
- **Synchronous:** `vim.system()` for simple operations
- **Async:** `process.new()` + `runner.call()` for operations that need progress/cancellation

Error handling provides context-aware messages with the original jj stderr output.

## Architecture Note

The builder uses Lua metatables: `__index` intercepts flag/option access and returns a new builder with the flag appended. `__call` triggers command execution. This gives us type-safe, discoverable command construction while keeping the implementation compact.
