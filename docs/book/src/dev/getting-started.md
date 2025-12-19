# Getting Started

## Prerequisites

- **Neovim 0.10+**
- **Jujutsu (jj)** - Install from [martinvonz/jj](https://martinvonz.github.io/jj/)
- **plenary.nvim** - Required dependency
- **Lua** knowledge (the entire plugin is Lua)

## Development Setup

1. Clone the repository:
   ```bash
   git clone <repo-url> neoj
   cd neoj
   ```

2. Ensure dependencies are available to Neovim. With lazy.nvim, point to the local path:
   ```lua
   { dir = "~/Code/neoj", dependencies = { "nvim-lua/plenary.nvim" } }
   ```

3. Create a test jj repository:
   ```bash
   mkdir /tmp/test-jj && cd /tmp/test-jj
   jj git init
   echo "hello" > test.txt
   jj describe -m "Initial commit"
   ```

4. Open Neovim in the test repo and run `:Neoj`

## Logging

Enable verbose logging for development:

```bash
export NEOGIT_LOG_CONSOLE="sync"
export NEOGIT_LOG_FILE="true"
export NEOGIT_LOG_LEVEL="debug"
```

Or at runtime:
```lua
:lua require("neoj.logger").config.use_file = true
:lua require("neoj.logger").config.level = 'debug'
```

Log file location: `~/.cache/nvim/neogit.log`

Log messages use scoped prefixes:
```
[JJ REPO] Starting refresh
[JJ REPO] Current change: qpvuntsm (Add feature)
[JJ CLI] Running: jj status
```

## Project Layout Quick Reference

| What | Where |
|------|-------|
| Main entry point | `lua/neoj.lua` |
| JJ backend | `lua/neoj/lib/jj/` |
| Status buffer | `lua/neoj/buffers/status/` |
| Config | `lua/neoj/config.lua` |
| Tests | `tests/specs/neoj/lib/jj/` |
| Plugin commands | `plugin/neoj.lua` |

## Making Changes

### Implementing a TODO

1. Find the TODO in the source (see [TODO Tracker](../migration/todos.md))
2. Read the surrounding code and comments for context
3. Look at the corresponding git module for reference (`lib/git/` has working implementations)
4. Implement the function
5. Run tests: `make test`
6. Test manually: Open `:Neoj` in a jj repo

### Adding a New JJ Command

1. Add the command config to `lib/jj/cli.lua` in the `command_configs` table
2. Add a type annotation class (`---@class JJCommandFoo: JJCommandBuilder`)
3. Add flags/options to the class
4. Test via `:lua print(vim.inspect(require("neoj.lib.jj").cli.yourcommand.call()))`

### Modifying the Status Buffer

1. Edit components in `buffers/status/ui.lua`
2. Test by opening `:Neoj` - the buffer re-renders on refresh (`r` key)
3. Use `ui.jj.claude.lua` as reference for JJ-specific components
