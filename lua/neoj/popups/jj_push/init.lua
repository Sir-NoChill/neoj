local popup = require("neoj.lib.popup")
local actions = require("neoj.popups.jj_push.actions")

local M = {}

function M.create(env)
  local p = popup
    .builder()
    :name("NeojPushPopup")
    :switch("a", "all", "Push all bookmarks")
    :switch("d", "deleted", "Push deleted bookmarks")
    :switch("n", "dry-run", "Dry run")
    :option("b", "bookmark", "", "Specific bookmark to push")
    :option("R", "remote", "", "Remote to push to")
    :group_heading("Push")
    :action("p", "Push", actions.push)
    :action("b", "Push bookmark", actions.push_bookmark)
    :env(env or {})
    :build()

  p:show()

  return p
end

return M
