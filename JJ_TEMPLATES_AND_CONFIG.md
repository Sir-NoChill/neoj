# JJ Templates and Configuration Guide

This document describes the templates and configuration needed to make Neogit work with Jujutsu (jj).

## JJ Templates Overview

JJ uses a powerful template system for formatting output. Templates are especially important for `jj log` to get structured, parseable output.

### Template Language Reference

Templates support:
- **Keywords**: `change_id`, `commit_id`, `description`, `author`, `committer`, `working_copy`, `branches`, `bookmarks`, `tags`
- **Functions**: `separate()`, `label()`, `if()`, `coalesce()`
- **Operators**: String concatenation, conditionals
- **Formatting**: Control colors, bold, underline via labels

### Useful Template Patterns

#### 1. Change ID + Commit ID
```lua
local template = [[change_id.short() " " commit_id.short()]]
-- Output: "qpvuntsm 0568c538"
```

#### 2. Full Log Entry (for parsing)
```lua
local template = [[
  separate(" ",
    change_id.short(),
    commit_id.short(),
    if(description, description.first_line(), "(no description)"),
    bookmarks,
    tags
  ) ++ "\n"
]]
-- Output: qpvuntsm 0568c538 Initial commit main
```

#### 3. Graph Log (for display)
```lua
local template = [[
  separate(" ",
    change_id.short(),
    if(description, description.first_line(), "(no description)")
  )
]]
-- Used with `jj log -T <template>` to get graph + info
```

#### 4. Detailed Change Info
```lua
local template = [[
  "Change ID: " change_id "\n"
  "Commit ID: " commit_id "\n"
  "Author:    " author "\n"
  "Committer: " committer "\n"
  "\n"
  description
]]
```

## Required Templates for Neogit

### For Status Parsing: `jj status`

**Command**: `jj status`

**Output Format** (built-in, no template needed):
```
Working copy changes:
M lua/neogit/status.lua
A lua/neogit/lib/jj/cli.lua
D old_file.lua

Untracked files:
? test.txt
```

**Parsing Strategy**:
```lua
-- lua/neogit/lib/jj/status.lua
local function parse_status(stdout)
  local modified = {}
  local untracked = {}
  local in_untracked_section = false

  for _, line in ipairs(stdout) do
    if line:match("^Working copy changes:") then
      in_untracked_section = false
    elseif line:match("^Untracked files:") then
      in_untracked_section = true
    elseif line:match("^[MADR] ") then
      -- Modified/Added/Deleted/Renamed file
      local mode, path = line:match("^([MADR]) (.+)$")
      table.insert(modified, { mode = mode, name = path })
    elseif line:match("^%? ") then
      -- Untracked file
      local path = line:match("^%? (.+)$")
      table.insert(untracked, { name = path })
    end
  end

  return {
    working_copy = { items = modified },
    untracked = { items = untracked }
  }
end
```

### For Log Parsing: `jj log`

**Command**:
```lua
jj.cli.log.template([[
  change_id.short() ++ "\0"
  ++ commit_id.short() ++ "\0"
  ++ if(description, description.first_line(), "(no description)") ++ "\0"
  ++ bookmarks ++ "\0"
  ++ "\n"
]]).revisions("::@").limit(50).call()
```

**Why null separators**: Prevents issues with descriptions containing spaces

**Parsing Strategy**:
```lua
local function parse_log_entry(line)
  local parts = vim.split(line, "\0", { plain = true })
  return {
    change_id = parts[1],
    commit_id = parts[2],
    description = parts[3],
    bookmarks = vim.split(parts[4] or "", " "),
  }
end
```

### For Current Change Info: `jj log -r @`

**Command**:
```lua
jj.cli.log.revisions("@").template([[
  change_id.short() ++ "\0"
  ++ commit_id.short() ++ "\0"
  ++ if(description, description, "(no description)") ++ "\0"
  ++ "\n"
]]).no_graph.call()
```

**Usage**:
```lua
-- Get working copy change ID and description
local result = jj.cli.log.revisions("@").template(...).no_graph.call()
local parts = vim.split(result.stdout[1], "\0")
local change_id = parts[1]
local commit_id = parts[2]
local description = parts[3]
```

### For Diff Parsing: `jj diff`

**Command**: `jj diff -r @` (or with specific revision)

**Output Format**: Standard unified diff (same as git)
```diff
diff --git a/file.lua b/file.lua
index abc123..def456 100644
--- a/file.lua
+++ b/file.lua
@@ -1,3 +1,4 @@
 local M = {}
+local new_line = true
 return M
```

**Note**: Can reuse git's diff parsing logic - format is identical!

### For Bookmark List: `jj bookmark list`

**Command**: `jj bookmark list`

**Output Format** (built-in):
```
main: qpvuntsm 0568c538 Initial commit
feature: rlvkpnrz 7f4e8b95 Add feature
```

**Parsing Strategy**:
```lua
local function parse_bookmark_list(stdout)
  local bookmarks = {}
  for _, line in ipairs(stdout) do
    -- Format: "name: change_id commit_id description..."
    local name, change_id, commit_id = line:match("^(%S+):%s+(%S+)%s+(%S+)")
    if name then
      table.insert(bookmarks, {
        name = name,
        change_id = change_id,
        commit_id = commit_id,
      })
    end
  end
  return bookmarks
end
```

## JJ Configuration for Neogit

### User-Level Config (`~/.jjconfig.toml`)

Recommended settings for Neogit compatibility:

```toml
[ui]
# Use color even when output isn't a TTY (for Neogit)
color = "always"

# Pager is disabled via CLI flag, but this ensures consistency
paginate = "never"

# Default editor (Neogit will override with its own buffer)
editor = "nvim"

# Diff format (unified diff is most compatible)
diff.format = "git"

[template-aliases]
# Custom template aliases can be defined here
# These can be referenced in templates via builtin:alias_name

# Compact format for log parsing
'format_compact' = '''
  separate("\0",
    change_id.short(),
    commit_id.short(),
    if(description, description.first_line(), "(no description)"),
    bookmarks.join(" ")
  )
'''

# Full format for detailed view
'format_detailed' = '''
  "Change:     " ++ change_id.short() ++ " (" ++ commit_id.short() ++ ")" ++ "\n" ++
  "Author:     " ++ author.name() ++ " <" ++ author.email() ++ ">" ++ "\n" ++
  "AuthorDate: " ++ author.timestamp() ++ "\n" ++
  if(bookmarks, "Bookmarks:  " ++ bookmarks.join(", ") ++ "\n", "") ++
  "\n" ++
  indent("    ", description)
'''
```

### Neogit Config (`lua/neogit/config.lua`)

```lua
M.values = {
  jj_executable = "jj",

  -- Auto-create new change after describe
  jj_auto_new = true,

  -- JJ-specific templates (can be overridden by users)
  jj_templates = {
    -- Log format: change_id, commit_id, description, bookmarks
    log = [[
      change_id.short() ++ "\0"
      ++ commit_id.short() ++ "\0"
      ++ if(description, description.first_line(), "(no description)") ++ "\0"
      ++ bookmarks.join(" ") ++ "\0"
      ++ "\n"
    ]],

    -- Current change format
    current = [[
      change_id.short() ++ "\0"
      ++ commit_id.short() ++ "\0"
      ++ if(description, description, "(no description)")
    ]],

    -- Detailed view format
    show = [[builtin:format_detailed]],
  },

  -- ... rest of config
}
```

## JJ Revsets (Selection Language)

JJ uses "revsets" instead of git's revision syntax. Key patterns:

### Common Revsets

| Revset | Meaning | Git Equivalent |
|--------|---------|----------------|
| `@` | Working copy change | `HEAD` |
| `@-` | Parent of working copy | `HEAD~1` |
| `@--` | Grandparent | `HEAD~2` |
| `@^` | First parent (merge) | `HEAD^1` |
| `::@` | Ancestors of @ (history) | `@~..@` |
| `@::` | Descendants of @ | N/A |
| `all()` | All changes | `--all` |
| `bookmarks()` | All bookmarked changes | All branch tips |
| `main` | Change at bookmark "main" | `refs/heads/main` |
| `description(pattern)` | Changes matching pattern | `--grep` |
| `author(pattern)` | By author | `--author` |
| `@-..@` | Range from parent to @ | `@~1..@` |

### For Neogit Usage

```lua
-- Get working copy info
jj.cli.log.revisions("@")

-- Get recent history (50 commits)
jj.cli.log.revisions("::@").limit(50)

-- Get all bookmarks
jj.cli.log.revisions("bookmarks()")

-- Get specific bookmark
jj.cli.log.revisions("main")

-- Get parent of working copy
jj.cli.log.revisions("@-")

-- Diff working copy against parent
jj.cli.diff.from("@-").to("@")
```

## Color and ANSI Handling

JJ outputs ANSI color codes when `--color=always` is used.

### ANSI Stripping

Neogit already has ANSI stripping in `process.lua`. For jj:

```lua
-- In cli.lua, the call options include:
local opts = {
  remove_ansi = true,  -- Strip ANSI codes before parsing
  -- ...
}
```

### Preserving Colors for Display

For display buffers (log view, diff view), keep colors:

```lua
-- When displaying to user
local opts = {
  remove_ansi = false,  -- Keep colors for display
  -- ...
}
```

## Working with Change IDs vs Commit IDs

JJ uses both:
- **Change ID**: Persistent identifier that survives rebases (e.g., `qpvuntsm`)
- **Commit ID**: Traditional git hash (e.g., `0568c538`)

### When to Use Which

**Change ID**:
- User-facing display (primary identifier)
- Tracking changes through rebases
- References in commands (`jj describe -r qpvuntsm`)

**Commit ID**:
- Git interop (pushing, fetching)
- Compatibility display
- Fallback when change ID not available

### Display Format

Recommended: Show both
```
Working copy: qpvuntsm (0568c538)
              ^^^^^^^^  ^^^^^^^^
              Change ID  Commit ID
```

## Error Handling

### Common JJ Errors

```lua
-- Not a jj repo
if res.stderr[1]:match("No workspace root found") then
  return { error = "not_jj_repo" }
end

-- No description set
if res.stderr[1]:match("No description set") then
  -- This is normal for new changes
  return { description = "(no description)" }
end

-- Conflicted files
if res.stderr[1]:match("has conflicts") then
  return { has_conflicts = true }
end
```

## Integration Examples

### Getting Current Change Info

```lua
-- lua/neogit/lib/jj/status.lua
function M.current_change()
  local result = jj.cli.log
    .revisions("@")
    .template(config.values.jj_templates.current)
    .no_graph
    .call({ hidden = true })

  if result.code ~= 0 then
    return nil
  end

  local parts = vim.split(result.stdout[1], "\0")
  return {
    change_id = parts[1],
    commit_id = parts[2],
    description = parts[3] or "(no description)",
  }
end
```

### Getting Modified Files

```lua
-- lua/neogit/lib/jj/status.lua
function M.modified_files()
  local result = jj.cli.status.call({ hidden = true })

  if result.code ~= 0 then
    return {}
  end

  return parse_status(result.stdout)
end
```

### Creating a Change Description

```lua
-- lua/neogit/lib/jj/commit.lua
function M.describe(message, auto_new)
  local result = jj.cli.describe.message(message).call({ await = true })

  if result.code ~= 0 then
    return { success = false, error = result.stderr }
  end

  -- Optionally create new change on top
  if auto_new then
    jj.cli.new.no_edit.call({ await = true })
  end

  return { success = true }
end
```

### Getting Log Entries

```lua
-- lua/neogit/lib/jj/log.lua
function M.list(opts)
  opts = opts or {}
  local limit = opts.limit or 100
  local revset = opts.revset or "::@"

  local result = jj.cli.log
    .revisions(revset)
    .template(config.values.jj_templates.log)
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

## Testing Templates

To test templates interactively:

```bash
# Test log template
jj log -r ::@ -n 5 -T 'change_id.short() ++ "\0" ++ description.first_line() ++ "\n"'

# Test current change template
jj log -r @ --no-graph -T 'change_id.short() ++ " " ++ commit_id.short()'

# Test with color
jj log -r ::@ --color=always | cat -A  # Show ANSI codes

# Test without color
jj log -r ::@ --color=never
```

## Advanced: Custom Template Functions

Users can define custom template functions in `~/.jjconfig.toml`:

```toml
[template-aliases]
# Show change ID with commit ID in parens
'my_id' = 'change_id.short() ++ " (" ++ commit_id.short() ++ ")"'

# Truncate description to 50 chars
'short_desc' = 'description.first_line().substr(0, 50)'

# Show bookmarks or "(no bookmarks)"
'show_bookmarks' = 'if(bookmarks, bookmarks.join(", "), "(no bookmarks)")'
```

Then use in Neogit:

```lua
-- Use custom template alias
local template = [[builtin:my_id ++ " " ++ builtin:short_desc]]
jj.cli.log.template(template).call()
```

## Summary: Key Templates for MVP

For the MVP (Phase 1), you need these templates:

1. **Status**: No template needed, parse `jj status` output
2. **Current change**: `change_id.short() ++ "\0" ++ commit_id.short() ++ "\0" ++ description`
3. **Log entries**: `change_id.short() ++ "\0" ++ commit_id.short() ++ "\0" ++ description.first_line() ++ "\0" ++ bookmarks.join(" ")`
4. **Diff**: No template needed, uses standard unified diff

Store these in `config.values.jj_templates` and reference them from the JJ modules.
