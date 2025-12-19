---@class NeogitJJLib
---@field repo      NeogitRepo
---@field bookmark  NeogitJJBookmark
---@field cli       NeogitJJCLI
---@field config    NeogitJJConfig
---@field diff      NeogitJJDiff
---@field log       NeogitJJLog
---@field status    NeogitJJStatus
---@field restore   NeogitJJRestore
---@field squash    NeogitJJSquash
---@field rebase    NeogitJJRebase
---@field undo      NeogitJJUndo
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
