# Log Module

**File:** `lua/neoj/lib/jj/log.lua` (163 lines)
**Status:** 0% implemented (all functions raise errors)

## Purpose

Parses `jj log` output into structured change entries for the log view and the "Recent changes" section of the status buffer.

## Template Format

Log entries use null-separated fields for reliable parsing:

```
change_id\0commit_id\0description\0bookmarks\n
```

The template is defined in config:

```lua
jj_templates = {
  log = [[change_id.short() ++ "\0" ++ commit_id.short() ++ "\0"
          ++ if(description, description.first_line(), "(no description)")
          ++ "\0" ++ bookmarks]],
}
```

## Functions to Implement

### `parse_log_entry(line)`

Parse a single null-separated log line into a structured table:

```lua
-- Input: "qpvuntsm\00568c538\0Add feature\0main"
-- Output: {
--   change_id = "qpvuntsm",
--   commit_id = "0568c538",
--   description = "Add feature",
--   bookmarks = { "main" },
-- }
```

### `M.list(opts)`

Get log entries with optional filtering:

```lua
-- opts.revset: JJ revset expression (e.g., "@::", "ancestors(@, 10)")
-- opts.limit: Maximum number of entries
-- opts.template: Override template
```

Should call `jj.cli.log.no_graph.revisions(revset).template(tmpl).call()`.

### `M.recent(limit)`

Get recent changes for the status buffer's "Recent changes" section. Convenience wrapper around `M.list()`:

```lua
function M.recent(limit)
  return M.list({
    revset = "ancestors(@, " .. (limit or 10) .. ")",
    limit = limit or 10,
  })
end
```

### `M.for_range(range, limit)`

Get log entries for a specific revset range:

```lua
M.for_range("main..@")  -- changes since main
M.for_range("@::")      -- descendants of current
```

### `M.parse(raw)`

Optional compatibility function for parsing raw jj output. May not be needed if `parse_log_entry` handles everything.

### `M.register()`

Register a refresh callback so the log module participates in `repo:refresh()`.

## Implementation Notes

- Use `--no-graph` flag for parseable output (graph characters break parsing)
- JJ's `--template` flag allows precise control of output format
- Null separators (`\0`) are used instead of spaces/tabs to handle descriptions containing whitespace
- Bookmark names can contain spaces in theory but rarely do in practice
