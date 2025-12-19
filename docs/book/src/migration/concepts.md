# Git vs JJ Concepts

Understanding the conceptual mapping between git and jj is essential for the migration.

## Mental Model

| Git | JJ | Notes |
|-----|-----|-------|
| Commit | Change | Changes have persistent IDs that survive rewrites |
| HEAD | `@` (working copy change) | Always points to current change |
| Branch | Bookmark | Bookmarks don't auto-advance on `new` |
| Staging area (index) | *Does not exist* | Working copy IS the commit |
| `git add` + `git commit` | `jj describe` + `jj new` | Describe sets message, new starts fresh |
| `git stash` | *Not needed* | Changes live in the working copy change |
| `git log` | `jj log` | Shows change graph |
| `git diff` | `jj diff` | Same unified format |
| `git rebase` | `jj rebase` | Automatic conflict tracking |
| `git push` | `jj git push` | Via git backend |
| `git fetch` | `jj git fetch` | Via git backend |
| `git reset` | `jj restore` / `jj undo` | Different semantics |
| `git cherry-pick` | `jj new` + `jj squash` | No direct equivalent |
| `git merge` | `jj new A B` | Create change with multiple parents |
| Ref / SHA | Change ID / Commit ID | Change IDs are persistent, commit IDs change on rewrite |

## Key Workflow Differences

### No Staging Area

This is the biggest conceptual change. In git:

```
edit file → git add → git commit
```

In jj:

```
edit file → done (changes are already in the working copy change)
jj describe  → set the commit message
jj new       → start a new change (previous one is "committed")
```

The working copy is always a valid change. There's no distinction between "staged" and "unstaged".

### Persistent Change IDs

Git commits have SHA hashes that change on rebase/amend. JJ changes have two IDs:

- **Change ID** (`qpvuntsm`): Persistent across rewrites. Use this to refer to changes.
- **Commit ID** (`0568c538`): Git-compatible hash. Changes on rewrite.

### Immutable History

In JJ, you don't "amend" commits. Instead:
1. Edit the working copy (changes go to `@`)
2. `jj describe` to update the message
3. `jj squash` to fold changes into the parent

Rewriting history is safe because change IDs persist.

### Automatic Conflict Resolution

JJ tracks conflicts as first-class data. When a rebase creates conflicts:
- The change is recorded *with* conflicts (not blocked)
- You can resolve at any time
- Conflict state is visible in `jj status` and `jj log`

### Bookmarks vs Branches

Git branches auto-advance: when you commit on `main`, the branch moves forward. JJ bookmarks don't:

```bash
jj new           # creates new change, but bookmarks stay
jj bookmark move main --to @   # explicit move needed
```

This means bookmark management is more explicit but also more predictable.

## Impact on Plugin Design

| Neogit Feature | Neoj Equivalent |
|----------------|-----------------|
| Stage/unstage keymaps | Remove entirely |
| Staged section in status | Remove |
| Unstaged section | Rename to "Working copy changes" |
| HEAD display | Current change display (change ID + commit ID) |
| Branch display | Bookmark display |
| Commit popup | Describe popup + New popup |
| Amend action | `jj describe` (message) or `jj squash` (files) |
| Stash popup | Remove |
| Worktree popup | Remove |
| Bisect popup | Remove |
