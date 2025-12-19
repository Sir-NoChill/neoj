--[[
JJ Repository State Management

This module manages jujutsu repository state using a singleton pattern with
caching.

1. STATE STRUCTURE:
   - current: The @ change (replaces git's HEAD)
   - bookmarks: JJ bookmarks (don't auto-advance like branches)
   - working_copy: No staging area
   - untracked: Explicit untrack
   - recent: Change history
   - git_remote: Optional git tracking
]]

local logger = require("neoj.logger")
local Path = require("plenary.path")
local jj = require("neoj.lib.jj")

---@class NeojRepoState
---@field workspace_root      string Absolute path to the workspace root (from `jj workspace root`)
---@field jj_dir              string Absolute path to the .jj/ directory
---@field current             NeojRepoCurrent Current change (@ in jj)
---@field bookmarks           NeojRepoBookmarks Bookmarks pointing to or near current change
---@field working_copy        NeojRepoWorkingCopy Modified/added/deleted files
---@field untracked           NeojRepoUntracked Untracked files (jj auto-tracks most files)
---@field recent              NeojRepoRecent Recent changes (for log view)
---@field git_remote          NeojRepoGitRemote|nil Git remote tracking info (optional)
---@field jj_path             fun(...): Path Helper to construct .jj/ paths
---@field refresh             fun(self, opts: table|nil) Refresh repository state

---@class NeojRepoCurrent
---@field change_id       string|nil The persistent change ID (e.g., "qpvuntsm") - survives rebases
---@field commit_id       string|nil The git-compatible commit hash (e.g., "0568c538")
---@field description     string|nil Commit description (can be empty string)
---@field is_empty        boolean Whether the change has any file modifications
---@field has_conflicts   boolean|nil Whether the change has unresolved conflicts

---@class NeojRepoBookmarkItem
---@field name            string Bookmark name (e.g., "main", "origin/main")
---@field change_id       string Change ID this bookmark points to
---@field commit_id       string|nil Commit hash
---@field is_current      boolean Whether this bookmark points to current change (@)
---@field is_remote       boolean Whether this is a remote bookmark
---@field tracking        string|nil Remote bookmark being tracked (e.g., "origin/main")

---@class NeojRepoBookmarks
---@field items           NeojRepoBookmarkItem[] List of bookmarks

---@class NeojRepoWorkingCopy
---@field items           StatusItem[] Modified/added/deleted files in working copy

---@class NeojRepoUntracked
---@field items           StatusItem[] Untracked files (jj auto-tracks most files)

---@class NeojRepoRecent
---@field items           CommitItem[] Recent changes (for log view)

---@class NeojRepoGitRemote
---@field upstream        string|nil Upstream ref (e.g., "origin/main")
---@field ahead           number Number of commits ahead of upstream
---@field behind          number Number of commits behind upstream
---@field has_upstream    boolean Whether upstream tracking is configured
---@field needs_push      boolean Whether ahead > 0
---@field needs_pull      boolean Whether behind > 0

---@class NeojRepoState
local Repo = {}

-- Instance cache: Maps workspace_root -> NeojRepoState
-- Cache by workspace_root
local instanceCache = {}

---Creates a new repository state instance for a jj workspace
---IMPORTANT: This caches by workspace_root, not by the input directory.
---Use instance() instead of calling this directly.
---@param cwd string|nil Current working directory (defaults to vim.uv.cwd())
---@return NeojRepoState|nil Repository state, or nil if not in a jj workspace
function Repo.create(cwd)
  cwd = cwd or vim.uv.cwd()

  logger.debug("[JJ REPO]: Creating repository instance for: " .. cwd)

  -- Detect workspace root using jj CLI
  local workspace_root = jj.cli.workspace_root(cwd)

  if not workspace_root or workspace_root == "" then
    logger.warn("[JJ REPO]: Not in a jj workspace: " .. cwd)
    return nil
  end

  logger.debug("[JJ REPO]: Workspace root detected: " .. workspace_root)
  workspace_root = vim.fs.normalize(workspace_root)


  -- Create initial state structure (simpler than git!)
  -- Aligns with JJ's philosophy: "few states as possible"
  local state = {
    workspace_root = workspace_root,
    jj_dir = workspace_root .. "/.jj",

    -- Current change (@ in jj) - replaces git's HEAD
    current = {
      change_id = nil,      -- Persistent ID (survives rewrites)
      commit_id = nil,      -- Git-compatible hash
      description = nil,    -- Commit message (can be empty)
      is_empty = false,     -- Whether change has file modifications
      has_conflicts = false, -- Whether change has unresolved conflicts
    },

    -- Bookmarks (JJ's branch-like refs that don't auto-advance)
    bookmarks = {
      items = {},
    },

    -- Working copy changes (single section - no staging area!)
    working_copy = {
      items = {},
    },

    -- Untracked files (rare in JJ - it auto-tracks most files)
    untracked = {
      items = {},
    },

    -- Recent changes (for log view)
    recent = {
      items = {},
    },

    -- Git remote tracking (optional - only for git-backed repos)
    git_remote = nil,  -- Will be populated if tracking a git remote
  }

  setmetatable(state, { __index = Repo })
  instanceCache[workspace_root] = state

  return state
end

-- Helper function to construct .jj/ paths (like git_path but for jj)
---@param ... string Path components
---@return Path
function Repo:jj_path(...)
  return Path:new(self.jj_dir):joinpath(...)
end

-- Refresh function - updates repository state
---@param opts table|nil Options for refresh (can include filter)
---Refreshes repository state by calling status parsing functions
---This is the central orchestrator that updates all state fields
---@param opts? table Optional refresh options (currently unused)
function Repo:refresh(opts)
  logger.debug("[JJ REPO] Starting refresh")

  -- Import status module (lazy loaded)
  local status = require("neoj.lib.jj.status")

  -- Update current change info (@ in jj)
  local success, result = pcall(status.current_change)
  if success and result then
    self.current.change_id = result.change_id
    self.current.commit_id = result.commit_id
    self.current.description = result.description
    self.current.is_empty = result.is_empty or false
    self.current.has_conflicts = result.has_conflicts or false
    logger.debug(string.format("[JJ REPO] Current change: %s (%s)", result.change_id or "nil", result.description or "nil"))
  else
    logger.warn(string.format("[JJ REPO] Failed to get current change: %s", result or "unknown error"))
  end

  -- Update working copy and untracked file lists
  local meta = {}
  status.register(meta)
  if meta.update_status then
    local success2, err2 = pcall(meta.update_status, self, opts and opts.filter)
    if not success2 then
      logger.warn("[JJ REPO] Failed to update status: " .. tostring(err2))
    end
  end

  -- Update recent changes list
  local log = require("neoj.lib.jj.log")
  local success3, recent_or_err = pcall(log.recent, 10)
  if success3 and recent_or_err then
    self.recent.items = vim.tbl_map(function(entry)
      return {
        change_id = entry.change_id,
        commit_id = entry.commit_id,
        description = entry.message,
        bookmarks = entry.bookmarks,
        is_current = entry.change_id == self.current.change_id,
      }
    end, recent_or_err)
  else
    logger.warn("[JJ REPO] Failed to get recent changes: " .. tostring(recent_or_err))
  end

  -- Update bookmarks
  local bookmark = require("neoj.lib.jj.bookmark")
  local success4, bmarks_or_err = pcall(bookmark.get_bookmark_info)
  if success4 and bmarks_or_err then
    self.bookmarks.items = vim.tbl_map(function(b)
      return {
        name = b.name,
        change_id = b.change_id,
        commit_id = b.commit_id,
        is_current = b.change_id ~= nil
          and self.current.change_id ~= nil
          and b.change_id:sub(1, math.min(#b.change_id, #self.current.change_id))
            == self.current.change_id:sub(1, math.min(#b.change_id, #self.current.change_id)),
        is_remote = b.name:find("@") ~= nil,
        tracking = b.tracking,
      }
    end, bmarks_or_err)
  else
    logger.warn("[JJ REPO] Failed to get bookmarks: " .. tostring(bmarks_or_err))
  end

  logger.debug("[JJ REPO] Refresh complete")
end


---Returns singleton repository instance for current directory
---Creates new instance if needed, caches by workspace_root for reuse
---@param dir? string Directory to check (can be subdirectory)
---@return NeojRepoState|nil Repository state, or nil if not in a jj workspace
function Repo.instance(dir)
  dir = dir or vim.uv.cwd()
  dir = vim.fs.normalize(dir)

  -- First, try to detect workspace root from this directory
  local workspace_root = jj.cli.workspace_root(dir)

  if workspace_root and workspace_root ~= "" then
    workspace_root = vim.fs.normalize(workspace_root)

    -- Check cache by workspace_root (not by input dir!)
    if instanceCache[workspace_root] then
      logger.debug("[JJ REPO]: Returning cached instance for: " .. workspace_root)
      return instanceCache[workspace_root]
    else
      -- Create new instance for this workspace root
      logger.debug("[JJ REPO]: Creating new instance for: " .. workspace_root)
      return Repo.create(workspace_root)
    end
  end

  -- Fallback: search for .jj directory upward
  local jj_dirs = vim.fs.find(
    ".jj",
    { type = "directory", limit = 1, path = dir, upward = true }
  )

  if #jj_dirs > 0 then
    -- Found .jj directory - get parent directory (workspace root)
    local parent_dir = vim.fs.dirname(jj_dirs[1])
    return Repo.instance(parent_dir)
  else
    logger.debug("[JJ REPO]: Not in a jj workspace: " .. dir)
    return nil
  end
end

---Clears instance cache to force reload
---Useful when repository state changes externally (e.g., after jj operations)
function Repo.reset()
  logger.debug("[JJ REPO]: Resetting instance cache")
  instanceCache = {}  -- Reset to empty table, not nil
end

return Repo

