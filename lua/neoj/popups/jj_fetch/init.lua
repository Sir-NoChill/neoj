local popup = require("neoj.lib.popup")
local actions = require("neoj.popups.jj_fetch.actions")

local M = {}

function M.create(env)
  local p = popup
    .builder()
    :name("NeojFetchPopup")
    :switch("a", "all-remotes", "Fetch from all remotes")
    :option("R", "remote", "", "Remote to fetch from")
    :option("b", "branch", "", "Specific bookmark to fetch")
    :group_heading("Fetch")
    :action("f", "Fetch", actions.fetch)
    :env(env or {})
    :build()

  p:show()

  return p
end

return M
