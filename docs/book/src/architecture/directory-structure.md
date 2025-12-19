# Directory Structure

```
lua/neoj/
├── neoj.lua                    # Main entry point (setup, open, action)
├── config.lua                  # Configuration with defaults + JJ settings
├── logger.lua                  # Plenary-based logging
├── autocmds.lua                # Neovim autocommands
├── client.lua                  # RPC client
├── process.lua                 # Subprocess execution
├── runner.lua                  # Command runner (sync/async)
├── spinner.lua                 # Loading indicator
├── watcher.lua                 # File system watcher
│
├── lib/
│   ├── jj/                     # ★ JJ backend (new)
│   │   ├── cli.lua             #   Command builder (903 lines, complete)
│   │   ├── repository.lua      #   State management (singleton, partial)
│   │   ├── status.lua          #   Status parsing (partial)
│   │   ├── log.lua             #   Log parsing (stub)
│   │   ├── diff.lua            #   Diff parsing (stub)
│   │   └── bookmark.lua        #   Bookmark management (stub)
│   │
│   ├── jj.lua                  # JJ module loader (metatable)
│   ├── git/                    # Git backend (inherited from neogit)
│   │   ├── cli.lua             #   Git command builder
│   │   ├── status.lua          #   Git status parsing
│   │   ├── branch.lua          #   Branch operations
│   │   ├── stash.lua           #   Stash operations
│   │   └── …                   #   (~20 more git modules)
│   │
│   ├── git.lua                 # Git module loader
│   ├── ui/                     # Custom UI rendering library
│   │   ├── init.lua            #   UI entry point + diff rendering
│   │   ├── component.lua       #   Component base class
│   │   ├── renderer.lua        #   Component tree → buffer lines
│   │   ├── helpers.lua         #   UI helper functions
│   │   └── debug.lua           #   UI debugging utilities
│   │
│   ├── popup/                  # Popup framework
│   │   ├── init.lua            #   Popup lifecycle
│   │   ├── builder.lua         #   Fluent popup definition
│   │   └── ui.lua              #   Popup rendering
│   │
│   ├── buffer.lua              # Buffer management
│   ├── state.lua               # Persistent user settings
│   ├── color.lua               # Color utilities
│   ├── hl.lua                  # Highlight groups
│   ├── input.lua               # User input helpers
│   ├── notification.lua        # Notification system
│   ├── signs.lua               # Sign column management
│   ├── finder.lua              # Fuzzy finder integration
│   ├── event.lua               # Event system
│   ├── collection.lua          # Collection utilities
│   ├── util.lua                # General utilities
│   ├── jump.lua                # Cursor jump logic
│   ├── ansi.lua                # ANSI escape processing
│   ├── rpc.lua                 # RPC utilities
│   ├── record.lua              # Record utilities
│   ├── item_filter.lua         # Item filtering
│   └── graph/                  # Commit graph rendering
│       ├── kitty.lua           #   Kitty terminal graphics
│       └── unicode.lua         #   Unicode graph characters
│
├── buffers/                    # Buffer view implementations
│   ├── status/                 # ★ Primary buffer (being adapted for JJ)
│   │   ├── init.lua            #   Buffer setup, keymaps, lifecycle
│   │   ├── ui.lua              #   Rendering components
│   │   ├── ui.jj.claude.lua    #   Draft JJ UI components (not yet integrated)
│   │   └── actions.lua         #   Status buffer actions
│   │
│   ├── commit_view/            # Commit detail view
│   ├── log_view/               # Log/history view
│   ├── diff/                   # Diff view
│   ├── editor/                 # Commit message editor
│   ├── refs_view/              # References view
│   ├── reflog_view/            # Reflog view
│   ├── stash_list_view/        # Stash list (git-only, to be removed)
│   ├── commit_select_view/     # Commit picker
│   ├── rebase_editor/          # Interactive rebase editor
│   ├── process/                # Process output view
│   ├── fuzzy_finder.lua        # Fuzzy finder buffer
│   ├── git_command_history.lua # Command history
│   └── common.lua              # Shared buffer utilities
│
├── popups/                     # Command popup definitions
│   ├── init.lua                # Popup registry
│   ├── branch/                 # Branch operations
│   ├── commit/                 # Commit operations
│   ├── diff/                   # Diff options
│   ├── fetch/                  # Fetch operations
│   ├── help/                   # Help popup
│   ├── log/                    # Log options
│   ├── merge/                  # Merge operations
│   ├── pull/                   # Pull operations
│   ├── push/                   # Push operations
│   ├── rebase/                 # Rebase operations
│   ├── remote/                 # Remote management
│   ├── reset/                  # Reset operations
│   ├── revert/                 # Revert operations
│   ├── stash/                  # Stash operations (git-only)
│   ├── tag/                    # Tag operations
│   └── worktree/               # Worktree operations (git-only)
│
├── integrations/               # Third-party integrations
│   └── diffview.lua            # diffview.nvim integration
│
└── vendor/                     # Vendored dependencies

plugin/
└── neoj.lua                    # Neovim plugin registration (commands)

tests/
├── specs/neoj/lib/jj/          # JJ module tests
│   ├── cli_spec.lua
│   ├── repository_spec.lua
│   ├── status_spec.lua
│   ├── log_spec.lua
│   ├── diff_spec.lua
│   └── bookmark_spec.lua
├── util/
│   ├── jj_harness.lua          # JJ test setup/teardown
│   └── git_harness.lua         # Git test utilities
└── fixtures/                   # Test fixtures
```

## File Counts

| Directory | Files | Status |
|-----------|-------|--------|
| `lib/jj/` | 6 | New for JJ migration |
| `lib/git/` | ~20 | Inherited from neogit |
| `buffers/` | ~15 | Partially adapted |
| `popups/` | ~16 | Not yet adapted |
| `lib/ui/` | 5 | Shared (no changes needed) |
| `tests/specs/neoj/lib/jj/` | 6 | Scaffold with pending tests |
