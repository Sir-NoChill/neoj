local popup = require("neoj.lib.popup")
local actions = require("neoj.popups.bookmark.actions")

local M = {}

function M.create(env)
  local p = popup
    .builder()
    :name("NeojBookmarkPopup")
    :option("r", "revision", "@", "Revision")
    :group_heading("Create")
    :action("c", "Create", actions.create)
    :new_action_group("Manage")
    :action("d", "Delete", actions.delete)
    :action("m", "Move to revision", actions.move)
    :action("r", "Rename", actions.rename)
    :env(env or {})
    :build()

  p:show()

  return p
end

return M
