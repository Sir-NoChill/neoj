local Path = require("plenary.path")
local jj = require("neoj.lib.jj")
local util = require("neoj.lib.util")
local Collection = require("neoj.lib.collection")
local logger = require("neoj.logger")

---@class StatusItem
---@field mode string Mode character: M (modified), A (added), D (deleted), R (renamed)
---@field diff Diff
---@field absolute_path string
---@field escaped_path string
---@field original_name string|nil For renamed files
---@field name string
---@field first number
---@field last number
---@field oid string|nil optional object id
---@field commit CommitLogEntry|nil optional commit
---@field folded boolean|nil
---@field hunks Hunk[]|nil

---@class NeogitJJStatus
local M = {}

-- TODO: Implement update_file function
-- This should create a StatusItem from parsed jj status output
-- Reference: git/status.lua:49 (update_file function)
--
-- IMPLEMENTATION NOTES:
-- 1. Take mode (M/A/D/R), name, and optional original_name
-- 2. Build absolute_path and escaped_path using Path
-- 3. Create StatusItem structure
-- 4. Call jj.diff.build(section, item) to populate diff
--
---@param section string Section name ("working_copy" or "untracked")
---@param cwd string Working directory path
---@param file StatusItem|nil Previous file data (for caching diffs)
---@param mode string Status mode (M/A/D/R/?)
---@param name string File path
---@param original_name string|nil Original name for renamed files
---@return StatusItem
local function update_file(section, cwd, file, mode, name, original_name)
  -- TODO: Implement file item creation
  -- See git/status.lua:49-70 for reference structure
  error("TODO: Implement update_file")
end

-- TODO: Implement item_collection function
-- This caches existing items and invalidates diffs when needed
-- Reference: git/status.lua:77-88
--
-- IMPLEMENTATION NOTES:
-- 1. Takes state table and section name
-- 2. Returns Collection of items keyed by filename
-- 3. Invalidates cached diffs for items matching filter
--
---@param state table Repository state
---@param section string Section name
---@param filter ItemFilter Filter for selective updates
---@return Collection
local function item_collection(state, section, filter)
  -- TODO: Implement collection caching logic
  error("TODO: Implement item_collection")
end

-- TODO: Implement update_status function
-- This parses `jj status` output and updates state
-- Reference: git/status.lua:90-183
--
-- IMPLEMENTATION NOTES:
-- 1. Call jj.cli.status.call({ hidden = true })
-- 2. Parse output line by line:
--    - "Working copy changes:" section → working_copy.items
--    - "Untracked files:" section → untracked.items
-- 3. Line format:
--    - "M path/to/file" → Modified
--    - "A path/to/file" → Added
--    - "D path/to/file" → Deleted
--    - "R old → new" → Renamed (capture both names)
--    - "? path/to/file" → Untracked
-- 4. Update state.working_copy.items and state.untracked.items
--
-- JJ STATUS OUTPUT EXAMPLE:
--   Working copy changes:
--   M lua/neoj/status.lua
--   A lua/neoj/lib/jj/cli.lua
--   D old_file.lua
--   R old_name.lua → new_name.lua
--
--   Untracked files:
--   ? test.txt
--   ? notes.md
--
---@param state table Repository state to update
---@param filter ItemFilter Filter for selective updates
local function update_status(state, filter)
  -- TODO: Parse jj status output
  -- Structure:
  -- 1. Cache old file items (for diff reuse)
  -- 2. Reset state.working_copy.items and state.untracked.items
  -- 3. Call jj.cli.status.call()
  -- 4. Parse output sections:
  --    - Track whether in "Working copy changes:" or "Untracked files:" section
  --    - Match lines with patterns: "^M ", "^A ", "^D ", "^R .* → ", "^? "
  -- 5. Create StatusItems with update_file()
  -- 6. Populate state tables

  error("TODO: Implement update_status")
end

-- TODO: Implement current_change function
-- Gets info about the working copy change (@ in jj)
-- Reference: See JJ_TEMPLATES_AND_CONFIG.md "Getting Current Change Info"
--
-- IMPLEMENTATION NOTES:
-- 1. Call jj.cli.log.revisions("@").template(...).no_graph.call()
-- 2. Use template from config.values.jj_templates.current
-- 3. Parse null-separated output: change_id\0commit_id\0description
-- 4. Return structured data
--
---@return table|nil {change_id: string, commit_id: string, description: string}
function M.current_change()
  -- TODO: Get working copy (@) change info using jj log
  error("TODO: Implement current_change")
end

-- TODO: Implement register function
-- Sets up refresh callback for repository state
-- Reference: git/status.lua (end of file)
--
---@param meta table
function M.register(meta)
  -- TODO: Register status refresh function
  -- meta.update_status = update_status
end

return M
