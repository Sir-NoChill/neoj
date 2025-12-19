# Migration Strategy

## Approach: Direct Replacement

This is a **direct replacement** migration - git functionality is being replaced with jj equivalents, not maintained alongside them. The git backend code (`lib/git/`) remains in the codebase for reference during development but will eventually be removed.

## Phases

### Phase 1: Core Infrastructure (Complete)

- [x] Rename `neogit` → `neoj` across codebase
- [x] Create `lib/jj/cli.lua` - command builder
- [x] Create `lib/jj/repository.lua` - state management skeleton
- [x] Create `lib/jj/status.lua` - status parsing scaffold
- [x] Add JJ config options (`jj_executable`, `jj_templates`)
- [x] Update entry points to detect JJ repos

### Phase 2: Status Buffer MVP (In Progress)

- [x] `status.current_change()` - parse `@` info
- [ ] `status.update_status()` - parse `jj status` output
- [ ] `status.update_file()` - create StatusItem from file entries
- [ ] Integrate JJ components into `status/ui.lua`
- [ ] Wire up basic keymaps (refresh, quit, open file, view diff)
- [ ] Repository refresh cycle (refresh → re-render)

### Phase 3: Essential Operations

- [ ] `diff.lua` - parse `jj diff` output (copy from git, use `--git` flag)
- [ ] `log.lua` - parse `jj log` with custom templates
- [ ] Describe popup (replaces commit popup)
- [ ] New change action
- [ ] File diff view (inline + full buffer)

### Phase 4: Bookmark & Remote

- [ ] `bookmark.lua` - parse and manage bookmarks
- [ ] Bookmark popup (replaces branch popup)
- [ ] `jj git push` / `jj git fetch` integration
- [ ] Remote management popup

### Phase 5: Advanced Operations

- [ ] Squash operations
- [ ] Rebase popup adaptation
- [ ] Undo/redo support
- [ ] Abandon change
- [ ] Edit (switch to different change)
- [ ] Conflict resolution UI

### Phase 6: Cleanup

- [ ] Remove git-specific buffers (stash, worktree, bisect)
- [ ] Remove git-specific popups
- [ ] Remove `lib/git/` entirely
- [ ] Update all remaining "neogit" references
- [ ] Remove debug print statements
- [ ] Fix error messages (git → jj)
- [ ] Update documentation and help text

## Files to Delete (Phase 6)

### From `lib/git/`:
- `index.lua` - No index in JJ
- `stash.lua` - No stash
- `worktree.lua` - Not applicable
- `bisect.lua` - Not in JJ
- `hooks.lua` - Different in JJ
- `refs.lua` - Different ref model

### From `popups/`:
- `stash/` - Not applicable
- `worktree/` - Not applicable
- `bisect/` - Not available

### From `buffers/`:
- `stash_list_view/` - Not applicable
- `reflog_view/` - Replace with operation log if needed

## Priority Guidance

1. **Get status buffer rendering** - This is the highest-value deliverable
2. **Get diff working** - Easiest module (copy from git)
3. **Get describe working** - Core workflow action
4. **Everything else** - Can be added incrementally
