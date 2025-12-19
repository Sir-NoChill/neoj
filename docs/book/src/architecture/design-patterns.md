# Design Patterns

## Metatable-based Lazy Loading

Both `lib/jj.lua` and `lib/git.lua` use `__index` metatables to defer module loading:

```lua
-- lib/jj.lua
local M = {}

setmetatable(M, {
  __index = function(tbl, key)
    if key == "repo" then
      return require("neoj.lib.jj.repository")
    end
    local ok, module = pcall(require, "neoj.lib.jj." .. key)
    if ok then
      rawset(tbl, key, module)
      return module
    end
  end,
})
```

Accessing `jj.cli` triggers `require("neoj.lib.jj.cli")` on first use, then caches it. The `repo` key is special-cased to return the repository singleton.

## CLI Builder Pattern

Commands are constructed with a chainable fluent interface:

```lua
local jj = require("neoj.lib.jj")

-- Simple command
jj.cli.status.call({ hidden = true })

-- Chained options
jj.cli.log
  .no_graph
  .revisions("@")
  .template(config.values.jj_templates.current)
  .call({ hidden = true, trim = true })

-- With file arguments
jj.cli.diff.revision("@").files("src/main.lua").call()
```

The builder works via metatables: each flag/option access returns a new builder instance with the flag appended. `.call()` finalizes and executes.

## Singleton Repository State

`lib/jj/repository.lua` maintains one state object per workspace root:

```lua
local instanceCache = {}  -- workspace_root -> NeojRepoState

function Repo.instance(dir)
  local root = jj.cli.workspace_root(dir)
  if instanceCache[root] then
    return instanceCache[root]
  end
  return Repo.create(root)
end
```

This ensures all buffers and actions within the same JJ workspace share a single, consistent state object.

## Buffer View Split (init + ui)

Every buffer type separates concerns into two files:

- **`init.lua`** - Buffer lifecycle, keymaps, action dispatching
- **`ui.lua`** - Pure rendering logic (component tree construction)

```lua
-- init.lua creates the buffer and wires up keymaps
function M:open(kind)
  self.buffer = Buffer.create({ ... })
  self.buffer:set_keymap("n", "q", function() self:close() end)
end

-- ui.lua builds the component tree from state
function M.Status(state)
  return Ui.col {
    CurrentChange(state),
    WorkingCopySection(state),
    ...
  }
end
```

## Popup Builder

Popups use a declarative builder to define switches, options, and actions:

```lua
local p = require("neoj.lib.popup")

p.builder()
  :name("commit")
  :switch("a", "amend", "Amend last commit")
  :option("m", "message", "", "Commit message")
  :action("c", "Commit", actions.commit)
  :build()
```

## Event-driven Refresh

After JJ operations complete, the repository state is refreshed and buffers re-render:

```
Action executes jj command
  → repo:refresh()
    → status.current_change() updates state
    → (future: status.update_status(), etc.)
  → Buffer re-renders from updated state
```

Neovim autocommands (`NeojCommitComplete`, etc.) allow external plugins to hook into these events.
