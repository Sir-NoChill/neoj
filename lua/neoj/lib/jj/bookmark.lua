local jj = require("neoj.lib.jj")
local config = require("neoj.config")
local util = require("neoj.lib.util")

---@class NeogitJJBookmark
local M = {}

-- TODO: Implement parse_bookmarks
-- Parses jj bookmark list output
-- Reference: See JJ_TEMPLATES_AND_CONFIG.md "For Bookmark List"
--
-- IMPLEMENTATION NOTES:
-- jj bookmark list output format:
--   main: qpvuntsm 0568c538 Initial commit
--   feature: rlvkpnrz 7f4e8b95 Add feature
--
-- Format: "name: change_id commit_id description..."
--
---@param output string[]
---@return table[]
local function parse_bookmarks(output)
  -- TODO: Implement bookmark parsing
  -- Steps:
  -- 1. For each line in output
  -- 2. Match pattern: "^(%S+):%s+(%S+)%s+(%S+)%s*(.*)"
  --    - Capture: name, change_id, commit_id, description (optional)
  -- 3. Return array of { name, change_id, commit_id, description }

  error("TODO: Implement parse_bookmarks")
end

-- TODO: Implement M.get_all_bookmarks
-- Gets list of all bookmarks
-- Reference: git/branch.lua:100-106 (get_local_branches)
--
---@return string[]
function M.get_all_bookmarks()
  -- TODO: Get all bookmark names
  -- Steps:
  -- 1. Call jj.cli.bookmark.list.call({ hidden = true })
  -- 2. Parse output with parse_bookmarks()
  -- 3. Extract just the names
  -- 4. Return string array of bookmark names

  error("TODO: Implement M.get_all_bookmarks")
end

-- TODO: Implement M.get_bookmark_info
-- Gets detailed info about bookmarks
--
---@return table[] Array of {name, change_id, commit_id}
function M.get_bookmark_info()
  -- TODO: Get full bookmark information
  -- Call jj.cli.bookmark.list and return parsed structure

  error("TODO: Implement M.get_bookmark_info")
end

-- TODO: Implement M.create
-- Creates a new bookmark
-- Reference: git/branch.lua (similar operations)
--
-- IMPLEMENTATION NOTES:
-- Command: jj bookmark create <name>
-- Or with revision: jj bookmark create <name> -r <revset>
--
---@param name string Bookmark name
---@param revset string|nil Revision (defaults to @)
---@return ProcessResult
function M.create(name, revset)
  -- TODO: Create bookmark
  -- Steps:
  -- 1. Build command: jj.cli.bookmark.create.args(name)
  -- 2. If revset provided: add .args("-r", revset)
  -- 3. Call with await = true
  -- 4. Return result

  error("TODO: Implement M.create")
end

-- TODO: Implement M.delete
-- Deletes a bookmark
--
-- IMPLEMENTATION NOTES:
-- Command: jj bookmark delete <name>
--
---@param name string Bookmark name
---@return ProcessResult
function M.delete(name)
  -- TODO: Delete bookmark
  -- Call jj.cli.bookmark.delete.args(name).call({ await = true })

  error("TODO: Implement M.delete")
end

-- TODO: Implement M.move
-- Moves bookmark to different revision
--
-- IMPLEMENTATION NOTES:
-- Command: jj bookmark move <name> -r <revset>
-- Can use --allow-backwards if needed
--
---@param name string Bookmark name
---@param revset string Target revision
---@param allow_backwards boolean|nil Allow moving bookmark backwards
---@return ProcessResult
function M.move(name, revset, allow_backwards)
  -- TODO: Move bookmark
  -- Steps:
  -- 1. Build: jj.cli.bookmark.move.args(name, "-r", revset)
  -- 2. If allow_backwards: add .allow_backwards
  -- 3. Call with await = true

  error("TODO: Implement M.move")
end

-- TODO: Implement M.set
-- Sets bookmark (create or update)
--
-- IMPLEMENTATION NOTES:
-- Command: jj bookmark set <name> -r <revset>
-- Combines create/move behavior
--
---@param name string Bookmark name
---@param revset string|nil Target revision (defaults to @)
---@return ProcessResult
function M.set(name, revset)
  -- TODO: Set bookmark
  -- Call jj.cli.bookmark.set.args(name).args("-r", revset or "@")

  error("TODO: Implement M.set")
end

-- TODO: Implement M.rename
-- Renames a bookmark
--
-- IMPLEMENTATION NOTES:
-- Command: jj bookmark rename <old> <new>
--
---@param old_name string Old bookmark name
---@param new_name string New bookmark name
---@return ProcessResult
function M.rename(old_name, new_name)
  -- TODO: Rename bookmark
  -- Call jj.cli.bookmark.rename.args(old_name, new_name)

  error("TODO: Implement M.rename")
end

-- TODO: Implement M.track
-- Tracks a remote bookmark
--
-- IMPLEMENTATION NOTES:
-- Command: jj bookmark track <name>@<remote>
-- Example: jj bookmark track main@origin
--
---@param name string Bookmark name
---@param remote string Remote name
---@return ProcessResult
function M.track(name, remote)
  -- TODO: Track remote bookmark
  -- Call jj.cli.bookmark.track.args(name .. "@" .. remote)

  error("TODO: Implement M.track")
end

-- TODO: Implement M.untrack
-- Untracks a remote bookmark
--
---@param name string Bookmark name
---@param remote string Remote name
---@return ProcessResult
function M.untrack(name, remote)
  -- TODO: Untrack remote bookmark
  -- Call jj.cli.bookmark.untrack.args(name .. "@" .. remote)

  error("TODO: Implement M.untrack")
end

-- TODO: Implement M.current
-- Gets current bookmark (if any)
-- Note: JJ bookmarks don't auto-advance, so "current" is conceptually different
--
-- IMPLEMENTATION NOTES:
-- Need to check which bookmark points to working copy (@)
-- May not have a simple equivalent - bookmarks don't track HEAD like git branches
--
---@return string|nil
function M.current()
  -- TODO: Find bookmark at working copy
  -- Options:
  -- 1. Get all bookmarks and check which points to @ change_id
  -- 2. Use jj log -r @ to see if any bookmarks are listed
  -- 3. Return nil if no bookmark at @
  --
  -- This is different from git because bookmarks don't auto-advance

  error("TODO: Implement M.current")
end

return M
