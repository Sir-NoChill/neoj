# Templates & Configuration

## JJ Template System

JJ has a powerful template language for formatting output, especially useful for `jj log`. Neoj uses custom templates to get structured, parseable output.

### Template Language

Templates support:

- **Keywords:** `change_id`, `commit_id`, `description`, `author`, `committer`, `bookmarks`, `tags`, `working_copy`
- **Methods:** `.short()`, `.first_line()`, `.hex()`
- **Functions:** `separate()`, `label()`, `if()`, `coalesce()`
- **Operators:** `++` (string concatenation), conditionals

### Configured Templates

In `config.lua`:

```lua
jj_templates = {
  -- For parsing log entries (null-separated for reliable splitting)
  log = [[change_id.short() ++ "\0" ++ commit_id.short() ++ "\0"
          ++ if(description, description.first_line(), "(no description)")
          ++ "\0" ++ bookmarks]],

  -- For getting current change info
  current = [[change_id.short() ++ "\0" ++ commit_id.short() ++ "\0"
              ++ if(description, description.first_line(), "(no description)")]],

  -- For detailed change view
  show = [[builtin:format_detailed]],
}
```

### Why Null Separators?

Descriptions and bookmark names can contain spaces. Using `\0` (null byte) as a field separator ensures reliable parsing:

```lua
local parts = vim.split(line, "\0")
-- parts[1] = change_id
-- parts[2] = commit_id
-- parts[3] = description (may contain spaces)
-- parts[4] = bookmarks
```

### Template Examples

```lua
-- Change ID + Commit ID
[[change_id.short() " " commit_id.short()]]
-- → "qpvuntsm 0568c538"

-- Full log entry
[[separate(" ", change_id.short(), commit_id.short(),
    if(description, description.first_line(), "(no description)"),
    bookmarks)]]
-- → "qpvuntsm 0568c538 Initial commit main"

-- Detailed change info
[["Change ID: " ++ change_id ++ "\n"
  ++ "Commit ID: " ++ commit_id ++ "\n"
  ++ "Author:    " ++ author ++ "\n"
  ++ "\n" ++ description]]
```

## Configuration

### JJ-specific Config Options

```lua
require("neoj").setup({
  -- Path to jj executable (default: "jj")
  jj_executable = "jj",

  -- Override templates
  jj_templates = {
    log = [[...]],
    current = [[...]],
    show = [[...]],
  },
})
```

### Config Functions

```lua
local config = require("neoj.config")

-- Get jj executable path
config.get_jj_executable()  -- "jj"

-- Access template strings
config.values.jj_templates.log
config.values.jj_templates.current
```

### Full Config

Neoj inherits Neogit's extensive configuration system. Most options still reference git concepts and will be adapted as the migration progresses. Key JJ additions:

| Option | Default | Description |
|--------|---------|-------------|
| `jj_executable` | `"jj"` | Path to jj binary |
| `jj_templates.log` | *(see above)* | Template for log parsing |
| `jj_templates.current` | *(see above)* | Template for current change |
| `jj_templates.show` | `"builtin:format_detailed"` | Template for change detail |
