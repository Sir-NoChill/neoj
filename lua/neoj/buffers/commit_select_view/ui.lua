local util = require("neoj.lib.util")
local Ui = require("neoj.lib.ui")
local text = Ui.text
local row = Ui.row

local M = {}

---@param commits CommitLogEntry[]
---@return table
function M.View(commits)
  return util.filter_map(commits, function(commit)
    if commit.change_id or commit.oid then
      local id = commit.change_id or commit.abbreviated_commit or commit.oid or ""
      local short_id = id:sub(1, 8)
      local msg = commit.message or commit.subject or "(no description)"

      return row({
        text.highlight("NeojObjectId")(short_id),
        text(" "),
        text(msg),
      }, { yankable = id, oid = commit.commit_id or commit.oid })
    end
  end)
end

return M
