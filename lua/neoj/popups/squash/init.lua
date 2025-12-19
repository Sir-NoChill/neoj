local popup = require("neoj.lib.popup")
local actions = require("neoj.popups.squash.actions")

local M = {}

function M.create(env)
  local p = popup
    .builder()
    :name("NeojSquashPopup")
    :option("r", "revision", "@", "Revision to squash")
    :option("m", "message", "", "Description for destination")
    :group_heading("Squash")
    :action("s", "Squash into parent", actions.squash)
    :action("S", "Squash with message", actions.squash_with_message)
    :env(env or {})
    :build()

  p:show()

  return p
end

return M
