# Current Progress

## Module Status

| Module | File | Completion | Notes |
|--------|------|------------|-------|
| CLI Builder | `lib/jj/cli.lua` | **100%** | All commands defined, execution working |
| Config | `config.lua` | **100%** | JJ options, Neoj highlight groups, popup mappings |
| Repository | `lib/jj/repository.lua` | **100%** | Full refresh: current, working_copy, bookmarks, recent |
| Status | `lib/jj/status.lua` | **100%** | current_change, update_status, update_file, is_empty, has_conflicts |
| Log | `lib/jj/log.lua` | **100%** | list, recent, for_range with template parsing |
| Diff | `lib/jj/diff.lua` | **100%** | Full unified diff parsing, lazy-load via metatable |
| Bookmark | `lib/jj/bookmark.lua` | **100%** | CRUD operations, current() with prefix matching |
| Status Buffer UI | `buffers/status/ui.lua` | **100%** | CurrentChange, Bookmarks, WorkingCopy, Untracked, Recent sections |
| Status Actions | `buffers/status/actions.lua` | **100%** | JJ discard, abandon, undo/redo; git stage/unstage removed from keymaps |
| Entry Points | `neoj.lua`, `plugin/neoj.lua` | **100%** | All bugs fixed, JJ-native |
| State | `lib/state.lua` | **100%** | No changes needed |
| Popups | `popups/` | **100%** | describe, bookmark, squash, jj_push, jj_fetch; git popups removed |
| Commit View | `buffers/commit_view/` | **100%** | Parses jj show --git, shows Change ID |
| Editor | `buffers/editor/` | **100%** | JJ-native, jjdescribe filetype |
| Diff Buffer | `buffers/diff/` | **100%** | Uses JJ repo working copy |
| Log View | `buffers/log_view/` | **100%** | JJ-native log entries |
| Refs View | `buffers/refs_view/` | **100%** | Shows JJ bookmarks |
| Reflog View | `buffers/reflog_view/` | **100%** | Shows JJ change history |
| Watcher | `watcher.lua` | **100%** | Watches .jj/ directory |
| Documentation | `doc/neoj.txt`, `README.md` | **100%** | Fully rewritten for JJ |

## Test Results

**207 tests passing** across the full suite. 4 pre-existing failures in inherited git tests.

| Test Suite | Count | Status |
|------------|-------|--------|
| Status | 13/13 | Pass |
| Repository | 13/13 | Pass |
| Diff | 12/12 | Pass |
| Log | 10/10 | Pass |
| Bookmark | 10/10 | Pass |
| Config | 105/105 | Pass |
| Docs | 2/2 | Pass |
| Other (inherited) | 42/42 | Pass |

## Highlight Groups

All `Neogit*` highlight groups renamed to `Neoj*` across 54 files. The `lib/git/` internal code retains `Neogit` names since it's legacy.

## Remaining Legacy Code

| Item | Status | Notes |
|------|--------|-------|
| `lib/git/` directory | Kept | Lazy-loaded, only accessed by dead code paths |
| `buffers/rebase_editor/` | Not ported | Git-interactive-rebase specific, no JJ equivalent |
| `integrations/diffview.lua` | Not ported | Git-specific integration |
| Old git popups (rebase, reset, etc.) | Kept but unmapped | In filesystem but not wired to any keymaps |
| `buffers/common.lua` | Partially ported | CommitEntry still has guarded git.log.branch_info call |
