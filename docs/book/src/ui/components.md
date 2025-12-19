# Component System

**Directory:** `lua/neoj/lib/ui/`

Neoj uses a custom declarative UI library for rendering buffers. Components are Lua tables that describe what to render; the renderer converts them to buffer lines.

## Core Components

### `text(content, opts)`

A text span with optional highlighting:

```lua
text("Hello", { highlight = "NeojBold" })
```

### `row { ... }`

A horizontal container - children are rendered on the same line:

```lua
row {
  text("Change: ", { highlight = "Label" }),
  text("qpvuntsm", { highlight = "NeojChangeId" }),
}
-- Renders: "Change: qpvuntsm"
```

### `col { ... }`

A vertical container - children are rendered on consecutive lines:

```lua
col {
  row { text("Line 1") },
  row { text("Line 2") },
}
```

### Component Options

Components accept options for behavior:

```lua
col({
  row { text("Section Title") },
  row { text("  item 1") },
  row { text("  item 2") },
}, {
  foldable = true,       -- Can be collapsed
  folded = false,        -- Initial fold state
  yankable = "abc123",   -- Value copied on `y`
  id = "working-copy",   -- Unique identifier
})
```

## Rendering Pipeline

```
Component Tree (Lua tables)
  → Renderer (lib/ui/renderer.lua)
    → Buffer lines + highlight regions
      → Neovim buffer (via nvim_buf_set_lines + nvim_buf_add_highlight)
```

The renderer:
1. Walks the component tree depth-first
2. Converts each component to buffer line(s) with highlight data
3. Tracks line-to-component mappings for interaction (clicking, folding)

## Layout Tracking

The UI system maintains a mapping from buffer line numbers back to their source components. This enables:

- **Fold toggling** - Knowing which component owns a line to toggle its fold state
- **Action dispatch** - When the user presses a key on a line, finding the relevant data item
- **Yankable items** - Copying the correct value (change ID, file path) for the line under cursor

## Building Custom Components

Components are just functions that return component trees:

```lua
local function MySection(items)
  local children = {}
  for _, item in ipairs(items) do
    table.insert(children, row {
      text(item.mode .. " ", { highlight = "NeojMode" }),
      text(item.path),
    })
  end

  return col({
    row { text("My Section (" .. #items .. ")") },
    col(children),
  }, { foldable = true })
end
```

## Highlight Groups

Neoj defines custom highlight groups (in `lib/hl.lua`) for semantic coloring:

| Group | Purpose |
|-------|---------|
| `NeojSectionTitle` | Section headers |
| `NeojChangeId` | Change IDs |
| `NeojCommitId` | Commit hashes |
| `NeojDiffAdd` | Added lines |
| `NeojDiffDelete` | Deleted lines |
| `NeojFilePath` | File paths |
| `NeojBold` | Emphasis |
