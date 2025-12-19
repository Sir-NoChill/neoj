local jj = require("neoj.lib.jj")
local util = require("neoj.lib.util")
local config = require("neoj.config")
local logger = require("neoj.logger")

---@class NeojJJLog
local M = {}

---@class CommitLogEntry
---@field change_id string JJ's persistent change identifier
---@field commit_id string Git commit hash (oid equivalent)
---@field message string commit description (first line)
---@field description string[] full description as list of lines
---@field bookmarks string[] list of bookmarks at this change
---@field subject string same as message (for compatibility)
---@field abbreviated_commit string short commit_id
---@field abbreviated_change string short change_id

---Parse a single unit-separator-delimited log entry
---@param line string Unit-separator-delimited log entry
---@return CommitLogEntry
local function parse_log_entry(line)
  local parts = vim.split(line, "\x1f", { plain = true, trimempty = false })

  local change_id = parts[1] and vim.trim(parts[1]) or nil
  local commit_id = parts[2] and vim.trim(parts[2]) or nil
  local message = parts[3] and vim.trim(parts[3]) or "(no description)"
  local bookmarks_str = parts[4] and vim.trim(parts[4]) or ""

  local bookmarks = {}
  if bookmarks_str ~= "" then
    bookmarks = vim.split(bookmarks_str, " ", { trimempty = true })
  end

  return {
    change_id = change_id,
    commit_id = commit_id,
    message = message,
    description = { message },
    bookmarks = bookmarks,
    subject = message,
    abbreviated_commit = commit_id,
    abbreviated_change = change_id,
  }
end

---Get log entries using jj log with template
---@param opts table|nil {revset: string, limit: number, template: string}
---@return CommitLogEntry[]
function M.list(opts)
  opts = opts or {}
  local revset = opts.revset or "::@"
  local limit = opts.limit or 100
  local template = opts.template or config.values.jj_templates.log

  local cmd = jj.cli.log.no_graph.revisions(revset).template(template)
  if limit then
    cmd = cmd.limit(limit)
  end
  local result = cmd.call({ hidden = true, trim = true, await = true })

  if result.code ~= 0 then
    logger.warn("[JJ LOG] Failed to get log: " .. table.concat(result.stderr or {}, "\n"))
    return {}
  end

  local entries = {}
  for _, line in ipairs(result.stdout) do
    if line ~= "" then
      local ok, entry = pcall(parse_log_entry, line)
      if ok and entry.change_id then
        table.insert(entries, entry)
      end
    end
  end

  return entries
end

---Get recent changes for display in status buffer
---@param limit number|nil
---@return CommitLogEntry[]
function M.recent(limit)
  return M.list({ revset = "::@", limit = limit or 10 })
end

---Get log entries for a revision range
---@param range string Revset expression
---@param limit number|nil
---@return CommitLogEntry[]
function M.for_range(range, limit)
  return M.list({ revset = range, limit = limit })
end

M.register = function(meta)
  -- No registration needed for now
end

return M
