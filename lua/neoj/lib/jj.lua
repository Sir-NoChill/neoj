---@class NeojJJLib
---@field repo      NeojRepo
---@field bookmark  NeojJJBookmark
---@field cli       NeojJJCLI
---@field config    NeojJJConfig
---@field diff      NeojJJDiff
---@field log       NeojJJLog
---@field status    NeojJJStatus
---@field restore   NeojJJRestore
---@field squash    NeojJJSquash
---@field rebase    NeojJJRebase
---@field undo      NeojJJUndo
local JJ = {}

-- Lazy-load JJ modules using metatable
-- This mirrors the structure of lua/neoj/lib/git.lua
setmetatable(JJ, {
  __index = function(_, k)
    if k == "repo" then
      return require("neoj.lib.jj.repository").instance()
    else
      return require("neoj.lib.jj." .. k)
    end
  end,
})

return JJ
