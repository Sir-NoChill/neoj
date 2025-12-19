local util = require("neoj.lib.util")

local Commit = require("neoj.buffers.common").CommitEntry
local Graph = require("neoj.buffers.common").CommitGraph

local M = {}

---@param commits CommitLogEntry[]
---@param remotes string[]
---@return table
function M.View(commits, remotes)
  return util.filter_map(commits, function(commit)
    if commit.oid then
      return Commit(commit, remotes, { graph = true, decorate = true })
    else
      return Graph(commit, #commits[1].abbreviated_commit + 1)
    end
  end)
end

return M
