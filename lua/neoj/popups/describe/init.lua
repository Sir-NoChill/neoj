local popup = require("neoj.lib.popup")
local actions = require("neoj.popups.describe.actions")

local M = {}

function M.create(env)
  local p = popup
    .builder()
    :name("NeojDescribePopup")
    :option("m", "message", "", "Description")
    :option("r", "revision", "@", "Revision to describe")
    :group_heading("Describe")
    :action("d", "Describe", actions.describe)
    :action("D", "Describe and new", actions.describe_and_new)
    :new_action_group("New")
    :action("n", "New change", actions.new_change)
    :action("N", "New with message", actions.new_change_with_message)
    :env(env or {})
    :build()

  p:show()

  return p
end

return M
