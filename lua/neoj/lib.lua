local M = {
  jj = require("neoj.lib.jj"),
  popup = require("neoj.lib.popup"),
  notification = require("neoj.lib.notification"),
}

-- Lazy-load git module only when accessed (for legacy popup compatibility)
setmetatable(M, {
  __index = function(_, k)
    if k == "git" then
      return require("neoj.lib.git")
    end
  end,
})

return M
