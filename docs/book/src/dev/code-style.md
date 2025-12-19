# Code Style

## Formatting

All Lua code is formatted with [stylua](https://github.com/JohnnyMorganz/StyLua). Configuration in `.stylua.toml`:

```toml
column_width = 120
line_endings = "Unix"
indent_type = "Spaces"
indent_width = 2
```

Run formatting:
```bash
make format
```

## Type Annotations

Use LuaLS type annotations for all public APIs:

```lua
---@class MyClass
---@field name string
---@field count number

---@param input string The input to process
---@param opts? table Optional configuration
---@return boolean success Whether the operation succeeded
function M.process(input, opts)
  ...
end
```

## Logging

Use scoped log prefixes for easy filtering:

```lua
local logger = require("neoj.logger")

logger.debug("[JJ REPO] Starting refresh")
logger.warn("[JJ CLI] Command failed: " .. cmd)
logger.error("[STATUS] Failed to parse output")
```

Scopes: `[JJ REPO]`, `[JJ CLI]`, `[JJ STATUS]`, `[JJ LOG]`, `[JJ DIFF]`, `[JJ BOOKMARK]`

## Module Pattern

All modules follow the same pattern:

```lua
local M = {}

-- Private functions (local)
local function helper()
  ...
end

-- Public API
function M.public_function()
  ...
end

return M
```

## Naming Conventions

| Convention | Example |
|-----------|---------|
| Modules | `snake_case` (`status.lua`, `cli.lua`) |
| Functions | `snake_case` (`current_change`, `update_status`) |
| Classes | `PascalCase` (`NeojRepoState`, `JJCommandBuilder`) |
| Constants | `UPPER_SNAKE` (rare, used in UI components) |
| Private functions | `local` scope, no underscore prefix |
| Config keys | `snake_case` (`jj_executable`, `jj_templates`) |

## Error Handling

- Use `pcall()` for operations that may fail (CLI calls, file I/O)
- Log errors with context before returning nil/false
- Use `error("TODO: ...")` for unimplemented functions (makes failures explicit)
- Don't silently swallow errors

```lua
local success, result = pcall(jj.cli.status.call, { hidden = true })
if not success then
  logger.error("[STATUS] Failed to get status: " .. tostring(result))
  return nil
end
```

## File Organization

- One concept per file in `lib/jj/`
- Buffer views split into `init.lua` (behavior) + `ui.lua` (rendering)
- Popup definitions split into `init.lua` (structure) + `actions.lua` (implementation)
- Keep files under ~500 lines; split if growing beyond that
