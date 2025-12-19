# Architecture Overview

Neoj inherits Neogit's layered architecture while adding a parallel JJ backend alongside the existing git layer.

## Layer Diagram

```
┌─────────────────────────────────────────────────┐
│                  User Interface                  │
│  plugin/neoj.lua → lua/neoj.lua (entry point)   │
├─────────────────────────────────────────────────┤
│              Buffer Views Layer                   │
│  buffers/status/  buffers/log_view/  buffers/…   │
│  (init.lua = behavior, ui.lua = rendering)       │
├─────────────────────────────────────────────────┤
│              Popup System                         │
│  popups/{name}/init.lua  (switches, options)     │
│  popups/{name}/actions.lua  (git/jj commands)    │
├─────────────────────────────────────────────────┤
│              VCS Backend Layer                    │
│  ┌──────────────┐  ┌──────────────────────┐     │
│  │  lib/git/     │  │  lib/jj/             │     │
│  │  cli.lua      │  │  cli.lua (complete)  │     │
│  │  status.lua   │  │  status.lua (WIP)    │     │
│  │  branch.lua   │  │  bookmark.lua (stub) │     │
│  │  …            │  │  repository.lua      │     │
│  └──────────────┘  └──────────────────────┘     │
├─────────────────────────────────────────────────┤
│              Core Libraries                       │
│  lib/ui/  lib/buffer.lua  lib/state.lua          │
│  process.lua  runner.lua  config.lua             │
└─────────────────────────────────────────────────┘
```

## Key Principles

1. **Separation of VCS and UI** - Buffer views don't call `jj`/`git` directly; they read from repository state objects populated by the backend layer.

2. **Builder pattern for CLI** - Both `lib/git/cli.lua` and `lib/jj/cli.lua` use a chainable builder to construct shell commands with type safety.

3. **Singleton repository state** - `lib/jj/repository.lua` caches a single state object per workspace root. Refreshing updates this object in place so all consumers see the latest state.

4. **Buffer = init.lua + ui.lua** - Every buffer view separates behavior (keymaps, actions, lifecycle) from presentation (component tree rendering).

5. **Lazy module loading** - `lib/jj.lua` and `lib/git.lua` use metatables with `__index` to defer `require()` until a submodule is actually accessed.

## Data Flow

```
User action (keymap / command)
  → Buffer dispatches action
    → Action calls jj.cli (builds + executes command)
      → Result parsed by jj/status.lua, jj/log.lua, etc.
        → Repository state updated
          → Buffer re-renders from state
```

## Module Ownership

| Concern | Module(s) |
|---------|-----------|
| Plugin bootstrap | `plugin/neoj.lua`, `lua/neoj.lua` |
| Configuration | `config.lua` |
| JJ commands | `lib/jj/cli.lua` |
| Repo state | `lib/jj/repository.lua` |
| Status parsing | `lib/jj/status.lua` |
| UI rendering | `lib/ui/`, `buffers/*/ui.lua` |
| Keymaps & actions | `buffers/*/init.lua`, `popups/*/actions.lua` |
| Persistent settings | `lib/state.lua` |
| Process execution | `process.lua`, `runner.lua` |
