local jj = require("neoj.lib.jj")
local config = require("neoj.config")
local util = require("neoj.lib.util")
local logger = require("neoj.logger")

---@class NeojJJBookmark
local M = {}

---Parse jj bookmark list output
---Format: "name: change_id commit_id description"
---Tracking lines: "  @remote: change_id commit_id description"
---@param output string[]
---@return table[]
local function parse_bookmarks(output)
  local bookmarks = {}
  local current_bookmark = nil

  for _, line in ipairs(output) do
    -- Tracking info (indented line starting with @remote:)
    local remote_name, remote_change_id, remote_commit_id = line:match("^%s+@(%S+):%s+(%S+)%s+(%S+)")
    if remote_name and current_bookmark then
      current_bookmark.tracking = remote_name
      current_bookmark.remote_change_id = remote_change_id
      current_bookmark.remote_commit_id = remote_commit_id
    else
      -- Main bookmark line
      local name, change_id, commit_id, desc = line:match("^(%S+):%s+(%S+)%s+(%S+)%s*(.*)")
      if name then
        current_bookmark = {
          name = name,
          change_id = change_id,
          commit_id = commit_id,
          description = desc ~= "" and vim.trim(desc) or nil,
          tracking = nil,
        }
        table.insert(bookmarks, current_bookmark)
      end
    end
  end

  return bookmarks
end

---Get list of all bookmark names
---@return string[]
function M.get_all_bookmarks()
  local result = jj.cli.bookmark.list.call({ hidden = true, await = true })
  if result.code ~= 0 then
    return {}
  end
  local parsed = parse_bookmarks(result.stdout)
  return vim.tbl_map(function(b)
    return b.name
  end, parsed)
end

---Get detailed info about all bookmarks
---@return table[]
function M.get_bookmark_info()
  local result = jj.cli.bookmark.list.call({ hidden = true, await = true })
  if result.code ~= 0 then
    return {}
  end
  return parse_bookmarks(result.stdout)
end

---Create a new bookmark
---@param name string Bookmark name
---@param revset string|nil Revision (defaults to @)
---@return table
function M.create(name, revset)
  local cmd = jj.cli.bookmark.create.args(name)
  if revset then
    cmd = cmd.args("-r", revset)
  end
  return cmd.call({ await = true })
end

---Delete a bookmark
---@param name string Bookmark name
---@return table
function M.delete(name)
  return jj.cli.bookmark.delete.args(name).call({ await = true })
end

---Move bookmark to different revision
---@param name string Bookmark name
---@param revset string Target revision
---@param allow_backwards boolean|nil Allow moving bookmark backwards
---@return table
function M.move(name, revset, allow_backwards)
  local cmd = jj.cli.bookmark.move.args(name, "--to", revset)
  if allow_backwards then
    cmd = cmd.allow_backwards
  end
  return cmd.call({ await = true })
end

---Set bookmark (create or update)
---@param name string Bookmark name
---@param revset string|nil Target revision (defaults to @)
---@return table
function M.set(name, revset)
  return jj.cli.bookmark.set.args(name, "-r", revset or "@").call({ await = true })
end

---Rename a bookmark
---@param old_name string Old bookmark name
---@param new_name string New bookmark name
---@return table
function M.rename(old_name, new_name)
  return jj.cli.bookmark.rename.args(old_name, new_name).call({ await = true })
end

---Track a remote bookmark
---@param name string Bookmark name
---@param remote string Remote name
---@return table
function M.track(name, remote)
  return jj.cli.bookmark.track.args(name .. "@" .. remote).call({ await = true })
end

---Untrack a remote bookmark
---@param name string Bookmark name
---@param remote string Remote name
---@return table
function M.untrack(name, remote)
  return jj.cli.bookmark.untrack.args(name .. "@" .. remote).call({ await = true })
end

---Get bookmarks pointing to the current change (@)
---@return string[] Bookmark names at current change
function M.current()
  local all = M.get_bookmark_info()
  local status = require("neoj.lib.jj.status")
  local current = status.current_change()
  if not current then
    return {}
  end

  local results = {}
  local current_id = current.change_id
  for _, b in ipairs(all) do
    -- Compare by prefix since bookmark list and log template may use different short lengths
    local min_len = math.min(#(b.change_id or ""), #(current_id or ""))
    if min_len > 0 and b.change_id:sub(1, min_len) == current_id:sub(1, min_len) then
      table.insert(results, b.name)
    end
  end
  return results
end

return M
