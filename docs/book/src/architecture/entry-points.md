# Plugin Entry Points

## plugin/neoj.lua

This is the Neovim plugin registration file. It defines user-facing commands:

| Command | Description |
|---------|-------------|
| `:Neoj` | Open the status buffer (main entry point) |
| `:NeojResetState` | Reset saved persistent settings |
| `:NeojLogCurrent` | Show jj log for the current file |
| `:NeojCommit` | Show commit view for a specific change |

All commands delegate to `require("neoj")` functions.

## lua/neoj.lua

The main module (~310 lines) with these key functions:

### `M.setup(opts)`

Called once during plugin initialization:

1. Validates Neovim version (0.10+ required)
2. Merges user config with defaults via `config.setup(opts)`
3. Initializes signs, autocommands, highlights, persistent state
4. Loads the status buffer module and popup registry

### `M.open(opts)`

Opens the status buffer or a specific popup:

1. Resolves the working directory
2. Detects whether the directory is a JJ repository via `jj.cli.is_jj_repo()`
3. Finds the workspace root via `jj.cli.workspace_root()`
4. Creates or retrieves a cached `jj.repo` instance
5. Calls `repo:refresh()` to populate state
6. Opens the status buffer

### `M.action(popup, action, args)`

Creates bindable function references for keymaps. Used by the popup system to wire up actions that can be invoked from status buffer keymaps.

### Known Issues in Entry Points

- **Debug print on line 118** - `print(repo.workspace_root)` should be removed
- **Wrong error message on line 166** - says "git repository" instead of "jj repository"
- **Line 232 TODO** - `M.action()` dispatch doesn't have JJ implementation yet
