# Milestone 8: Cleanup & Polish

**Goal:** Remove git-specific code, fix all remaining references, polish the experience.

**Depends on:** [M1-M7](./dependency-graph.md) (all features implemented)

**Unlocks:** Public release readiness

---

## Tasks

### M8-T1: Remove git-specific modules from `lib/git/`

**Files to delete:**

| File | Reason |
|------|--------|
| `lib/git/index.lua` | No index concept in JJ |
| `lib/git/stash.lua` | No stash in JJ |
| `lib/git/worktree.lua` | Not applicable |
| `lib/git/bisect.lua` | Not in JJ |
| `lib/git/hooks.lua` | Different in JJ |
| `lib/git/refs.lua` | Different ref model |
| `lib/git/sequencer.lua` | Git-specific |

**Decision needed:** Remove `lib/git/` entirely, or keep modules used by JJ (e.g., if diff parsing is still shared)?

### M8-T2: Remove git-specific buffers

**Files/directories to delete:**

| Path | Reason |
|------|--------|
| `buffers/stash_list_view/` | No stash in JJ |
| `buffers/git_command_history.lua` | Rename to `jj_command_history.lua` |

### M8-T3: Remove git-specific popups

**Directories to delete:**

| Path | Reason |
|------|--------|
| `popups/stash/` | No stash in JJ |
| `popups/worktree/` | Not applicable |
| `popups/bisect/` | Not in JJ |

Update `popups/init.lua` to remove their registrations.

### M8-T4: Fix all remaining "neogit" references

Locations identified:

| File | Line(s) | Issue |
|------|---------|-------|
| `config.lua` | 1 | Docstring says "neogit" |
| `client.lua` | 11, 14, 16, 18 | Path references |
| `lib/git/branch.lua` | 127, 133 | Config keys `neogit.baseBranch` |
| `lib/popup/builder.lua` | 16 | Docstring |
| `popups/tag/actions.lua` | 235 | Require path |
| `popups/branch_config/init.lua` | Multiple | Config keys |
| `popups/remote/actions.lua` | Config key | `neogit.askSetPushDefault` |
| `lib/buffer.lua` | Multiple | Namespace `neogit-buffer-` |
| `lib/jump.lua` | 65 | URI `neogit://` |
| `lib/git/index.lua` | 26 | Temp file naming |

### M8-T5: Update filetype and namespace strings

**Files:**
- `buffers/status/init.lua:99` — `filetype = "NeogitStatus"` → `"NeojStatus"`
- `lib/buffer.lua` — All `neogit-buffer-` namespace references
- `lib/jump.lua` — `neogit://` URI scheme → `neoj://`

### M8-T6: Clean up documentation files

Remove the `*.claude.md` and `*.claude.lua` planning files from the project root. Their content has been captured in this mdbook.

Files to remove:
```
CONFIG_ADDITIONS.claude.lua
DOCUMENTATION_SYNC_CHANGES.claude.md
FLOW_DIAGRAM.claude.txt
IMPLEMENTATION_COMPARISON.claude.md
INSTANCE_TESTS_EXAMPLE.claude.lua
JJ_DOCUMENTATION_INDEX.claude.md
JJ_FILES_SUMMARY.md
JJ_IMPLEMENTATION_GUIDE.md
JJ_MIGRATION_STRATEGY.md
JJ_REFACTORING_SUMMARY.claude.md
JJ_STATE_REFACTORING.claude.md
JJ_TEMPLATES_AND_CONFIG.md
JJ_UI_COMPONENTS.claude.lua
JJ_UI_MIGRATION_GUIDE.claude.md
JJ_UI_REFACTORING.claude.md
MODULE_RESPONSIBILITIES.claude.md
NEOJ_CONFIG_EXAMPLE.lua
PLUGIN_FLOW_EXPLANATION.claude.md
QUICK_START.claude.md
QUICK_TEST_GUIDE.claude.md
RECOMMENDATIONS.claude.md
REFRESH_IMPLEMENTATION.claude.md
RENAME_SUMMARY.md
REPOSITORY_ARCHITECTURE_ANALYSIS.claude.md
STATUS_UI_DRAFT_SUMMARY.claude.md
TESTING_GUIDE.claude.md
TESTING_REPOSITORY_INSTANCE.claude.md
TESTING_SUMMARY.claude.md
TEST_EXAMPLES.claude.md
UI_INTEGRATION_GUIDE.claude.md
```

### M8-T7: Update `plugin/neoj.lua` completions

**File:** `lua/neoj.lua:272-298`
**Depends on:** M4-T3, M5-T7

Update completion list to remove git-only popups (stash, worktree, bisect) and add JJ-specific ones (describe, bookmark, squash).

### M8-T8: Update highlight groups

**File:** `lua/neoj/lib/hl.lua`

Add JJ-specific highlights:
- `NeojChangeId` — Change ID display
- `NeojChangeIdHash` — Short change hash
- `NeojConflict` — Conflict indicator
- `NeojBookmark` — Bookmark names
- `NeojEmpty` — Empty change indicator

### M8-T9: Update autocommand event names

**File:** `lua/neoj/autocmds.lua`

Rename events:
- `NeogitCommitComplete` → `NeojDescribeComplete`
- `NeogitPushComplete` → `NeojPushComplete`
- etc.

### M8-T10: Update README.md

Rewrite to describe JJ functionality, not git. Update installation, usage, and configuration sections.

### M8-T11: Update doc/neogit.txt → doc/neoj.txt

Rename and rewrite the vimdoc help file.

---

## Verification

- [ ] `grep -r "neogit" lua/` returns zero results
- [ ] `grep -r "neogit" plugin/` returns zero results
- [ ] No git-specific buffers/popups remain
- [ ] No `*.claude.md` files in project root
- [ ] `make lint` passes
- [ ] `make format` passes
- [ ] `make test` passes
- [ ] `:help neoj` works
- [ ] README accurately describes the plugin
