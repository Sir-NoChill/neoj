local a = require("plenary.async")
local logger = require("neoj.logger")
local Path = require("plenary.path")
local jj = require("neoj.lib.jj")
local ItemFilter = require("neoj.lib.item_filter")
local util = require("neoj.lib.util")

-- JJ modules to aggregate (simpler than git - no staging, stash, sequencer)
local modules = {
  "status", -- MVP
  -- "log",    -- Phase 2
  -- "bookmark", -- Phase 3
}

---@class NeogitRepoState
---@field jj_path            fun(self, ...): Path
---@field refresh             fun(self, table)
---@field workspace_root      string Absolute path to the root of the workspace
---@field jj_dir              string Absolute path to the .jj/ directory
---@field head                NeogitRepoHead
---@field working_copy        NeogitRepoWorkingCopy JJ's equivalent of unstaged + staged
---@field untracked           NeogitRepoIndex
---@field recent              NeogitRepoRecent
---
---@class NeogitRepoHead
---@field change_id       string|nil The change ID of working copy (@)
---@field commit_id       string|nil The commit ID of working copy
---@field description     string|nil Commit description (can be empty)
---
---@class NeogitRepoWorkingCopy
---@field items           StatusItem[] Modified/added/deleted files in working copy
---
---@class NeogitRepoIndex
---@field items           StatusItem[]
---
---@class NeogitRepoRecent
---@field items           CommitItem[]

local M = {}
local instance_cache = nil

-- TODO: Implement create function
-- Creates a new repository state instance
-- Reference: git/repository.lua:102-150
--
-- IMPLEMENTATION NOTES:
-- 1. Get workspace_root using jj.cli.workspace_root(cwd)
-- 2. Set jj_dir to workspace_root/.jj
-- 3. Initialize empty state structure with:
--    - head: { change_id, commit_id, description }
--    - working_copy: { items = {} }
--    - untracked: { items = {} }
--    - recent: { items = {} }
-- 4. Add jj_path helper function (like git_path but for .jj dir)
-- 5. Add refresh function that calls each module's refresh
--
---@param cwd string|nil
---@return NeogitRepoState|nil
function M.create(cwd)
  -- TODO: Create repository state structure
  -- Key differences from git:
  -- - No staged/unstaged separation (just working_copy)
  -- - No stash, sequencer, rebase, merge state (for MVP)
  -- - Use change_id + commit_id instead of just oid
  --
  -- Structure:
  -- {
  --   workspace_root = "...",
  --   jj_dir = ".../.jj",
  --   head = { change_id, commit_id, description },
  --   working_copy = { items = {} },
  --   untracked = { items = {} },
  --   recent = { items = {} },
  --   jj_path = function(...) ... end,
  --   refresh = function(self, opts) ... end,
  -- }

  error("TODO: Implement repository state creation")
end

-- TODO: Implement instance function
-- Returns singleton repository instance
-- Reference: git/repository.lua:152-168
--
---@return NeogitRepoState
function M.instance()
  -- TODO: Implement singleton pattern
  -- 1. Return instance_cache if exists
  -- 2. Otherwise call create() and cache
  -- 3. Handle case where not in jj repo (return nil or error)

  error("TODO: Implement instance singleton")
end

-- TODO: Implement refresh function
-- Refreshes repository state by calling each module
-- Reference: git/repository.lua:170-213
--
-- IMPLEMENTATION NOTES:
-- 1. Create ItemFilter from opts (handles partial refresh)
-- 2. For each module in modules list:
--    - Require the module
--    - If module has refresh(), call it with (repo_state, filter)
-- 3. Handle async refresh pattern (see git version)
-- 4. Emit NeojStatusRefreshed autocmd when done
--
---@param state NeogitRepoState
---@param opts table|nil
local function refresh(state, opts)
  -- TODO: Implement refresh logic
  -- MVP: Just refresh status module
  -- Later: Add log, bookmark modules
  --
  -- Pattern:
  -- local filter = ItemFilter.create(opts)
  -- for _, module_name in ipairs(modules) do
  --   local module = require("neoj.lib.jj." .. module_name)
  --   if module.update_status then
  --     module.update_status(state, filter)
  --   end
  -- end

  error("TODO: Implement refresh")
end

-- TODO: Implement reset function
-- Clears instance cache to force reload
-- Reference: git/repository.lua:215-217
--
function M.reset()
  -- TODO: Clear instance_cache
  instance_cache = nil
end

return M
