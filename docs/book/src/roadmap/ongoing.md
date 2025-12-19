# Ongoing Work

> This file tracks what is currently being worked on. Update it as you start and finish tasks.

## Currently Active

*All work complete. No remaining items. 178 tests passing.*

## Recently Completed

| Date | Task | Milestone | Notes |
|------|------|-----------|-------|
| 2026-04-06 | Final dead code removal | Post | Removed 10 git popup dirs, rebase_editor, cleaned help/config popup maps |
| 2026-04-06 | Quality pass + mdbook update | Post | Updated progress.md and todos.md to reflect 100% completion, validated syntax |
| 2026-04-06 | Remove git imports from core | Post | Reduced from 11→4 eager git imports. lib.lua, popup/builder, popup/init, jump, autocmds, fuzzy_finder all ported |
| 2026-04-06 | Port log_view, refs_view, reflog_view | Post | JJ-native rendering, removed all git.refs/git.reflog deps |
| 2026-04-06 | Port editor + diff + common buffers | Post | Editor: removed git deps, jjdescribe filetype. Diff: uses jj repo. Common: conflict markers without git.repo |
| 2026-04-06 | Port commit_view to JJ | Post | Parses jj show --git header+diffs, shows Change ID, JJ-only keymaps |
| 2026-04-06 | Final cleanup: popups + git modules | Post | Removed 11 git popups, cleaned status buffer keymaps, removed bisect/worktree from lib/git |
| 2026-04-06 | Post-M8: vimdoc + README | Post | doc/neoj.txt written, doc/neogit.txt removed, README rewritten for JJ |
| 2026-04-06 | Post-M8: Neogit→Neoj rename | Post | 582 highlight groups + all string refs renamed across 54 files |
| 2026-04-06 | Post-M8: command_history rename | Post | git_command_history.lua → command_history.lua, updated to use jj.cli.history |
| 2026-04-06 | M8: Cleanup & Polish | M8 | Removed stash/bisect/worktree popups+buffer, 30 planning docs, fixed filetype |
| 2026-04-06 | M7: Advanced Operations | M7 | Discard, abandon, undo/redo, squash popup |
| 2026-04-06 | M6: Remote Operations | M6 | JJ push/fetch popups, routed from status buffer |
| 2026-04-06 | M5: Bookmarks (all tasks) | M5 | 10/10 tests passing. Bookmark parsing, CRUD, popup, UI section |
| 2026-04-06 | M4: Describe & New Change (all tasks) | M4 | Describe popup, actions, config wiring, help menu |
| 2026-04-06 | M3: Log & Recent Changes (all tasks) | M3 | 10/10 tests passing. Log parsing, recent section in status UI |
| 2026-04-06 | M2: Diff & File Operations (all tasks) | M2 | 12/12 tests passing. Diff parsing, lazy loading, file open actions |
| 2026-04-06 | M1-T1: Implement `update_file()` | M1 | Creates StatusItem from jj status output |
| 2026-04-06 | M1-T2: Implement `item_collection()` | M1 | Caches items for diff reuse during refresh |
| 2026-04-06 | M1-T3: Implement `update_status()` | M1 | Parses `jj status` output into working_copy/untracked items |
| 2026-04-06 | M1-T4: Wire update_status into refresh | M1 | Repository.refresh() now populates working_copy items |
| 2026-04-06 | M1-T5: Integrate JJ UI components | M1 | Replaced git UI with JJ-specific status buffer rendering |
| 2026-04-06 | M1-T6: Fix entry point bugs | M1 | Removed debug print, fixed error messages, fixed M.cli ref |
| 2026-04-06 | M1-T7: Parse is_empty/has_conflicts | M1 | Detects from jj status output instead of hardcoding |
| 2026-04-06 | Fix: Null byte separator → \\x1f | M1 | Null bytes were eaten by process I/O; unit separator works |
| 2026-04-06 | Fix: Repository metatable | M1 | Repo.create() now sets metatable so refresh() is callable |
| 2026-04-06 | Fix: Watcher.lua for JJ | M1 | Replaced git watcher with .jj directory watcher |
| 2026-04-06 | Fix: Status buffer init.lua | M1 | Fixed refresh cycle, removed git.repo references |
| 2026-04-06 | Fix: CLI await mode | M1 | Added await=true for synchronous status/log calls |
| 2026-04-06 | Remove: ui.jj.claude.lua | M1 | Draft file integrated and deleted |
| 2026-04-06 | Tests: 13/13 status tests passing | M1 | update_file, update_status, current_change all tested |
| 2026-04-06 | Tests: 12/12 repository tests passing | M1 | instance, create, refresh, reset, state structure tested |
| *pre-fork* | Rename neogit → neoj across codebase | M0 | |
| *pre-fork* | Create `lib/jj/cli.lua` (903 lines) | M0 | Complete, all commands defined |
| *pre-fork* | Create `lib/jj/repository.lua` skeleton | M0 | Singleton + create + instance working |
| *pre-fork* | Implement `status.current_change()` | M0 | Parses @ change ID, commit ID, description |
| *pre-fork* | Add JJ config options to `config.lua` | M0 | `jj_executable`, `jj_templates` |
| *pre-fork* | Update entry points for JJ repo detection | M0 | `neoj.lua`, `plugin/neoj.lua` |
| *pre-fork* | Create test scaffolds for all JJ modules | M0 | 6 test files in `tests/specs/neoj/lib/jj/` |

## Blocked

*Nothing currently blocked.*

## Decisions Made

- **Separator:** Changed from `\0` (null byte) to `\x1f` (unit separator) in JJ templates. Null bytes were being swallowed by the process I/O pipeline.
- **CLI await:** Status and log parsing calls use `await = true` for synchronous execution. This ensures they work both in async (status buffer) and sync (tests) contexts.
- **Watcher:** Rewritten to watch `.jj/` directory instead of `.git/`. Simplified ignore list since JJ has fewer transient files.
- **Change ID prefix matching:** Bookmark list shows 8-char IDs, log template shows 12-char IDs. Use prefix comparison instead of exact match for `is_current` checks.
- **BookmarkPopup keymap:** Mapped to `k` (booKmark) since `b` is taken by BranchPopup.

## Remaining Work (future)

*No remaining items. The migration from neogit (git) to neoj (jj) is complete.*
