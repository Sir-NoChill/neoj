local jj = require("neoj.lib.jj")
local util = require("neoj.lib.util")
local config = require("neoj.config")

---@class NeogitJJLog
local M = {}

---@class CommitLogEntry
---@field change_id string JJ's persistent change identifier
---@field commit_id string Git commit hash (oid equivalent)
---@field message string commit description (first line)
---@field description string[] full description as list of lines
---@field author_name string the name of the author
---@field author_email string the email of the author
---@field author_date string when the author committed
---@field committer_name string the name of the committer
---@field committer_email string the email of the committer
---@field committer_date string when the committer committed
---@field bookmarks string[] list of bookmarks at this change
---@field graph string the graph string (from jj log output)
---@field subject string same as message (for compatibility)
---@field abbreviated_commit string short commit_id
---@field abbreviated_change string short change_id

-- TODO: Implement parse_log_entry
-- Parses a single null-separated log entry
-- Reference: See JJ_TEMPLATES_AND_CONFIG.md "For Log Parsing"
--
-- IMPLEMENTATION NOTES:
-- Template output format (null-separated):
--   change_id\0commit_id\0description\0bookmarks\n
--
-- Example line:
--   "qpvuntsm\00568c538\0Initial commit\0main origin/main\n"
--
---@param line string Null-separated log entry
---@return CommitLogEntry
local function parse_log_entry(line)
  -- TODO: Implement log entry parsing
  -- Steps:
  -- 1. Split line by \0 (null separator)
  -- 2. Extract: parts[1]=change_id, parts[2]=commit_id, parts[3]=description, parts[4]=bookmarks
  -- 3. Split bookmarks by space
  -- 4. Create CommitLogEntry structure:
  --    {
  --      change_id = parts[1],
  --      commit_id = parts[2],
  --      message = parts[3],
  --      description = { parts[3] }, -- split by \n if multi-line
  --      bookmarks = vim.split(parts[4] or "", " "),
  --      subject = parts[3],
  --      abbreviated_commit = parts[2], -- already short from template
  --      abbreviated_change = parts[1],
  --    }

  error("TODO: Implement parse_log_entry")
end

-- TODO: Implement M.list
-- Gets log entries using jj log with template
-- Reference: git/log.lua (various list functions)
--
-- IMPLEMENTATION NOTES:
-- 1. Use template from config.values.jj_templates.log
-- 2. Call jj.cli.log.revisions(revset).template(tpl).limit(n).call()
-- 3. Parse each line with parse_log_entry()
-- 4. Return list of CommitLogEntry
--
-- Example call:
--   jj.cli.log.revisions("::@").template([[
--     change_id.short() ++ "\0"
--     ++ commit_id.short() ++ "\0"
--     ++ description.first_line() ++ "\0"
--     ++ bookmarks.join(" ") ++ "\0"
--   ]]).limit(100).call()
--
---@param opts table|nil {revset: string, limit: number, template: string}
---@return CommitLogEntry[]
function M.list(opts)
  -- TODO: Implement log listing
  opts = opts or {}
  local revset = opts.revset or "::@" -- ancestors of working copy
  local limit = opts.limit or 100
  local template = opts.template or config.values.jj_templates.log

  -- Steps:
  -- 1. Build jj log command with template
  -- 2. Execute and get stdout
  -- 3. Parse each line that's not empty
  -- 4. Return array of CommitLogEntry

  error("TODO: Implement M.list")
end

-- TODO: Implement M.parse (for git compatibility)
-- JJ doesn't use the same raw format, but we keep this for interface compat
-- Reference: git/log.lua:39-160
--
-- IMPLEMENTATION NOTES:
-- This may not be needed for MVP since we use templates
-- Can implement as wrapper around M.list() or leave unimplemented
--
---@param raw string[]
---@return CommitLogEntry[]
function M.parse(raw)
  -- TODO: Decide if this is needed
  -- Option 1: Parse raw jj log output without template (harder)
  -- Option 2: Not implement (use M.list with templates instead)
  -- Option 3: Implement as wrapper: return M.list()

  error("TODO: Implement or remove M.parse")
end

-- TODO: Implement M.recent (for status buffer)
-- Gets recent changes for display in status buffer
-- Reference: git module for similar pattern
--
-- IMPLEMENTATION NOTES:
-- 1. Call M.list({ revset = "::@", limit = 10 })
-- 2. Return as-is or transform to CommitItem format
--
---@param limit number|nil
---@return CommitLogEntry[]
function M.recent(limit)
  -- TODO: Get recent changes
  -- Just call M.list with small limit
  -- Used by status buffer to show recent commits

  error("TODO: Implement M.recent")
end

-- TODO: Implement M.for_range
-- Gets log entries for a revision range
--
-- IMPLEMENTATION NOTES:
-- JJ uses revsets, not ranges
-- Examples:
-- - "::@" - ancestors of working copy
-- - "@-::@" - from parent to working copy
-- - "bookmarks()" - all bookmarked changes
--
---@param range string Revset expression
---@param limit number|nil
---@return CommitLogEntry[]
function M.for_range(range, limit)
  -- TODO: Get log for revset range
  -- Call M.list({ revset = range, limit = limit })

  error("TODO: Implement M.for_range")
end

-- TODO: Implement M.register
-- Registers refresh callback
-- Reference: Similar pattern in git modules
--
---@param meta table
function M.register(meta)
  -- TODO: Register log refresh if needed
  -- May not be needed for MVP
  -- meta.update_log = function(...) end
end

return M
