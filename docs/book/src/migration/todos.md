# TODO Tracker

All JJ module TODOs have been implemented. This page tracks remaining inherited TODOs from the neogit codebase.

## Completed (all milestones)

All 71+ TODOs from the original JJ module scaffolding have been implemented:
- `status.lua` — update_file, item_collection, update_status, current_change, is_empty, has_conflicts
- `repository.lua` — create, instance, refresh (current + working_copy + bookmarks + recent)
- `diff.lua` — parse_diff_stats, build_diff_header, build_hunks, parse, build
- `log.lua` — parse_log_entry, list, recent, for_range
- `bookmark.lua` — parse_bookmarks, get_all, get_info, create, delete, move, set, rename, track, untrack, current

## Remaining Inherited TODOs

These are TODOs from the original neogit codebase in files that haven't been ported:

```
lua/neoj/lib/ui/init.lua:5         TODO: Add logging
lua/neoj/lib/ui/init.lua:640       TODO: Folding re-open issue
lua/neoj/lib/buffer.lua:432        TODO: Remove nvim 0.10 compat
lua/neoj/lib/buffer.lua:799        TODO: Need to find a way to turn off properly
lua/neoj/lib/graph/kitty.lua:301   TODO: implement at some point
lua/neoj/popups/log/init.lua:8     TODO: Figure out how this works
lua/neoj/popups/help/init.lua:6    TODO: Better alignment
lua/neoj/popups/revert/init.lua:9  TODO: Incompatible switch check
```

These are low priority and don't affect the JJ workflow.
