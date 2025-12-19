# Dependency Graph

> **All milestones complete.** Implemented 2026-04-06.

## Milestone Dependencies

```
✅ M1: Status Buffer MVP
 │
 ├──→ ✅ M2: Diff & File Operations
 │     │
 │     └──→ ✅ M4: Describe & New Change ──→ ✅ M6: Remote Operations
 │                │                                  │
 ├──→ ✅ M3: Log & Recent Changes                   │
 │     │                                              │
 │     ├──→ ✅ M5: Bookmarks ───────────────→ ✅ M6 │
 │     │                                              │
 │     └──→ ✅ M7: Advanced Operations ──────────────┤
 │                                                    │
 └────────────────────────────────────────────────→ ✅ M8: Cleanup & Polish
```

## Detailed Task Dependency Map

### M1: Status Buffer MVP

```
M1-T1: update_file()         ──┐
M1-T2: item_collection()     ──┼──→ M1-T3: update_status()
                                │
                  M1-T3 ────────┼──→ M1-T4: Wire into refresh()
                                │
                  M1-T4 ────────┼──→ M1-T5: Integrate UI components
                                │
M1-T6: Fix entry point bugs    │    (independent, do anytime)
M1-T7: Parse is_empty/conflicts│    (independent, do anytime)
```

### M2: Diff & File Operations

```
M2-T1: parse_diff_stats()    ──┐
M2-T2: build_diff_header()   ──┼──→ M2-T4: M.parse()
M2-T3: build_hunks()         ──┘         │
                                          ├──→ M2-T5: M.build()
                              M1-T1 ──────┘         │
                                                     ├──→ M2-T6: Wire into UI
                                          M1-T5 ────┘
                                          M1-T5 ─────────→ M2-T7: Open file action
```

### M3: Log & Recent Changes

```
M3-T1: parse_log_entry()  ──→ M3-T2: M.list()
                                  │
                                  ├──→ M3-T3: M.recent()
                                  │         │
                                  │    M1-T4 ┼──→ M3-T5: Wire into refresh()
                                  │         │              │
                                  │         │    M1-T5 ───→ M3-T6: Add RECENT_SECTION to UI
                                  │
                                  ├──→ M3-T4: M.for_range()
                                  │
                                  └──→ M3-T7: Decide on M.parse()
```

### M4: Describe & New Change

```
M4-T1: Describe popup def   ──→ M4-T2: Describe actions
                                    │
                              M4-T1 ┼──→ M4-T3: Register in popup registry
                                    │              │
                              M1-T5 ┼──→ M4-T4: Wire into status keymaps
                                    │
                                    ├──→ M4-T5: Adapt editor buffer
                                    │
                                    └──→ M4-T6: Fix M.action() dispatch
```

### M5: Bookmarks

```
M5-T1: parse_bookmarks()  ──→ M5-T2: get_all/get_info
                              │         │
                              │    M1-T4 ┼──→ M5-T5: Wire into refresh()
                              │         │              │
                              │         │    M1-T5 ───→ M5-T6: Add BOOKMARKS_SECTION
                              │
                              ├──→ M5-T3: CRUD operations ──→ M5-T7: Bookmark popup
                              │
                         M5-T2 ┼──→ M5-T4: M.current()
```

### M6: Remote Operations

```
M5-T3 ──→ M6-T1: Push popup
           M6-T2: Fetch popup             (independent)
M5-T5 ──→ M6-T3: Git remote tracking ──→ M6-T4: GIT_REMOTE_SECTION UI
M6-T1 ──┐
M6-T2 ──┼──→ M6-T5: Register keymaps
```

### M7: Advanced Operations

```
M1-T5 ──→ M7-T1: Discard/restore
M4-T1 ──→ M7-T2: Squash popup
M3-T2 ──→ M7-T3: Rebase popup
M1-T5 ──→ M7-T4: Abandon action
M3-T2 ──→ M7-T5: Edit action
           M7-T6: Undo/redo               (independent)
           M7-T7: Reset popup             (independent)
```

### M8: Cleanup & Polish

```
All M1-M7 ──→ M8-T1 through M8-T11       (all independent of each other)
```

## Parallelization Opportunities

These tasks can be worked on simultaneously:

### After M1 is complete:
- M2 (diff) and M3 (log) can proceed in parallel
- M1-T6 (bug fixes) and M1-T7 (is_empty parsing) are independent

### After M1-T5 (UI integration):
- M2-T7 (open file) can start immediately
- M3-T6 (recent section) can start once M3-T5 is done
- M5-T6 (bookmarks section) can start once M5-T5 is done

### Fully independent tasks (start anytime):
- M1-T6: Fix entry point bugs
- M7-T6: Undo/redo
- M7-T7: Reset popup
- M6-T2: Fetch popup
- All M8 cleanup tasks (once features are done)

## Critical Path

The longest dependency chain that determines minimum time to completion:

```
M1-T1 → M1-T3 → M1-T4 → M1-T5 → M4-T4 → M4-T6 → M6-T5 → M8
  │                                  │
  └─── Also needed: M2-T1..T5 ──────┘ (diff for describe context)
```

**The critical path runs through M1 → M2 → M4 → M6 → M8.**

M3 (log), M5 (bookmarks), and M7 (advanced) can be developed in parallel with the critical path once M1 is complete.
