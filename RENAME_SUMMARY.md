# Neogit → Neoj Rename Summary

This document summarizes the complete rename of the project from **Neogit** to **Neoj** in preparation for the transition to the jujutsu (jj) version control backend.

## What Was Renamed

### Directory Structure
- ✅ `lua/neogit/` → `lua/neoj/` (144 Lua files)
- ✅ `lua/neogit.lua` → `lua/neoj.lua` (main entry point)
- ✅ `plugin/neogit.lua` → `plugin/neoj.lua`
- ✅ `tests/specs/neogit/` → `tests/specs/neoj/`

### Commands
- ✅ `:Neogit` → `:Neoj`
- ✅ `:NeogitResetState` → `:NeojResetState`
- ✅ `:NeogitLogCurrent` → `:NeojLogCurrent`
- ✅ `:NeogitCommit` → `:NeojCommit`

### Internal References
- ✅ All `require("neogit.*")` → `require("neoj.*")` (all 144+ files updated)
- ✅ Autocmd events: `Neogit*` → `Neoj*`
  - `NeogitStatusRefresh` → `NeojStatusRefresh`
  - `NeogitCommitComplete` → `NeojCommitComplete`
  - `NeogitPushComplete` → `NeojPushComplete`
  - etc.
- ✅ Environment variables: `NEOGIT_*` → `NEOJ_*`
- ✅ Log paths: `neogit.log` → `neoj.log`
- ✅ Cache paths: `/neogit/` → `/neoj/`
- ✅ Test references: `neogit-test` → `neoj-test`

### Configuration
- ✅ Added `jj_executable` config option (default: `"jj"`)
- ✅ Added `get_jj_executable()` function in config module
- ✅ Created `NEOJ_CONFIG_EXAMPLE.lua` with recommended config

## Required Tools

### 1. **jujutsu (jj)** - REQUIRED
```bash
# Installation methods:
# Arch Linux
sudo pacman -S jujutsu

# Homebrew (macOS/Linux)
brew install jj

# Cargo
cargo install --git https://github.com/martinvonz/jj.git --bin jj jj-cli

# From source
git clone https://github.com/martinvonz/jj.git
cd jj
cargo build --release
sudo cp target/release/jj /usr/local/bin/
```

**Detected on this system**: `/usr/bin/jj` (version 0.36.0)

**Test installation**:
```bash
jj --version
# Should output: jj 0.36.0 (or similar)
```

### 2. **git** - Still Required
Git is still used for some interop operations with jj's git backend.

**Detected on this system**: `/usr/bin/git`

```bash
git --version
```

### 3. **Neovim 0.10+** - REQUIRED
```bash
nvim --version
# Must be 0.10 or higher
```

### 4. **plenary.nvim** - REQUIRED (Neovim Plugin)
Already a dependency of Neogit/Neoj. Used for async operations and testing.

```lua
-- In your plugin manager (e.g., lazy.nvim)
{
  "nvim-lua/plenary.nvim"
}
```

### 5. **Testing Tools** (Optional, for development)

#### Lua Testing (Plenary)
```bash
# Run from project root
make test

# Run specific test file
TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neoj/lib/jj/cli_spec.lua make test
```

#### E2E Testing (RSpec - Optional)
```bash
# Requires Ruby and bundler
bundle install
make specs
```

#### Linting
```bash
# Install selene (Lua linter)
cargo install selene

# Install typos (spell checker)
cargo install typos-cli

# Run linting
make lint
```

#### Formatting
```bash
# Install stylua (Lua formatter)
cargo install stylua

# Format code
make format
```

#### Type Checking
```bash
# Install llscheck (Lua Language Server)
# https://github.com/LuaLS/lua-language-server

# Run type checking
make typecheck
```

## Test Status

### ✅ Passing Tests (6/32 CLI tests)
The following JJ CLI tests are **passing**:
- Workspace root detection
- .jj directory detection
- Repository detection
- Builder pattern (tostring)
- Some status/diff tests that don't require repository state

### ❌ Expected Failures (26/32 CLI tests)
The following tests are **failing as expected** because the JJ backend modules (repository.lua, status.lua, log.lua, diff.lua) are not yet fully implemented:

```
Error: TODO: Implement instance singleton
```

This is correct TDD behavior - tests exist and fail until implementation is complete.

**To see test results**:
```bash
TEMP_DIR=$TEMP_DIR TEST_FILES=tests/specs/neoj/lib/jj/cli_spec.lua make test
```

## Installation for Users

### Using lazy.nvim

```lua
{
  "yourusername/neoj",  -- Update with your fork/repo
  dependencies = {
    "nvim-lua/plenary.nvim",
    "sindrets/diffview.nvim",  -- Optional
    "nvim-telescope/telescope.nvim",  -- Optional
  },
  config = function()
    require("neoj").setup({
      jj_executable = "/usr/bin/jj",  -- Path to jj binary
      git_executable = "/usr/bin/git",
      -- See NEOJ_CONFIG_EXAMPLE.lua for more options
    })
  end,
}
```

### Using packer.nvim

```lua
use {
  'yourusername/neoj',
  requires = {
    'nvim-lua/plenary.nvim',
    'sindrets/diffview.nvim',  -- Optional
    'nvim-telescope/telescope.nvim',  -- Optional
  },
  config = function()
    require('neoj').setup({
      jj_executable = "/usr/bin/jj",
    })
  end
}
```

## Basic Usage

```vim
" Open Neoj status buffer
:Neoj

" Open Neoj with specific kind
:Neoj kind=tab
:Neoj kind=split

" Open log for current file
:NeojLogCurrent

" View specific commit
:NeojCommit abc123

" Reset state (if things get stuck)
:NeojResetState
```

## Configuration Example

See `NEOJ_CONFIG_EXAMPLE.lua` for a complete configuration example with:
- JJ executable path
- JJ templates for parsing
- UI customization
- Keymaps
- Integrations
- Autocmd examples

## Environment Variables for Development

```bash
# Enable logging to console
export NEOJ_LOG_CONSOLE="sync"

# Enable logging to file (~/.cache/nvim/neoj.log)
export NEOJ_LOG_FILE="true"

# Set log level (debug, info, warn, error)
export NEOJ_LOG_LEVEL="debug"
```

Or at runtime in Neovim:
```lua
:lua require("neoj.logger").config.use_file = true
:lua require("neoj.logger").config.use_console = true
:lua require("neoj.logger").config.level = 'debug'
```

## Next Steps for Implementation

The rename is complete! The next steps are to implement the JJ backend modules following the TDD approach:

1. **Phase 1**: Implement `repository.lua` (state management)
2. **Phase 2**: Implement `status.lua` (parse jj status output)
3. **Phase 3**: Implement `diff.lua` (parse jj diff output)
4. **Phase 4**: Implement `log.lua` (parse jj log output)
5. **Phase 5** (Optional): Implement `bookmark.lua` (bookmark management)

See `JJ_IMPLEMENTATION_GUIDE.md` for detailed implementation instructions and TDD workflow.

## Files Created/Modified

### New Files
- `NEOJ_CONFIG_EXAMPLE.lua` - Example configuration
- `RENAME_SUMMARY.md` - This file
- `JJ_IMPLEMENTATION_GUIDE.md` - Implementation guide (already existed)
- `JJ_TEMPLATES_AND_CONFIG.md` - JJ template documentation (already existed)
- `JJ_FILES_SUMMARY.md` - File summary (already existed)
- `lua/neoj/lib/jj/*.lua` - JJ backend modules (7 files)
- `tests/specs/neoj/lib/jj/*_spec.lua` - Test files (6 files)
- `tests/util/jj_harness.lua` - Test harness

### Modified Files
- `lua/neoj/config.lua` - Added `jj_executable` and `get_jj_executable()`
- `plugin/neoj.lua` - Updated command names
- `Makefile` - Updated `NVIM_APPNAME` from `neogit-test` to `neoj-test`
- All 144 files in `lua/neoj/` - Updated require() statements

### Removed Files
- `plugin/neogit.lua` - Replaced by `plugin/neoj.lua`

## Verification Checklist

- [x] Project renamed from Neogit to Neoj
- [x] All require() statements updated
- [x] Commands updated (:Neoj, :NeojLogCurrent, etc.)
- [x] Test directories renamed
- [x] Configuration updated with jj_executable
- [x] JJ CLI builder functional (6/32 tests passing)
- [x] TDD tests failing as expected (26/32 with "TODO: Implement")
- [x] jj binary detected: `/usr/bin/jj` (version 0.36.0)
- [x] Configuration example created
- [x] Documentation updated

## Known Issues / Expected Behavior

1. **Most tests are failing** - This is expected! The JJ backend modules are templates with TODO markers. As you implement each module following the TDD workflow in `JJ_IMPLEMENTATION_GUIDE.md`, tests will start passing.

2. **Git backend still active** - The original git backend code is still present and functional. This is intentional - you can test the rename with git repos while implementing the jj backend.

3. **JJ templates not yet in config by default** - The `jj_templates` configuration is documented in `NEOJ_CONFIG_EXAMPLE.lua` but not yet in the default config. This will be added when the JJ modules are implemented.

## Support

For issues or questions:
- Check `JJ_IMPLEMENTATION_GUIDE.md` for implementation help
- Check `JJ_TEMPLATES_AND_CONFIG.md` for jj template syntax
- Check test files in `tests/specs/neoj/lib/jj/` for usage examples
- See jj documentation: https://docs.jj-vcs.dev/

## License

Same as original Neogit project (MIT License)
