local M = {}

local jj = require("neoj.lib.jj")
local notification = require("neoj.lib.notification")
local a = require("plenary.async")

---Fetch from remote(s)
---@param popup PopupData
function M.fetch(popup)
  return a.void(function()
    local args = popup:get_arguments()
    local cmd = jj.cli.git.fetch

    for _, arg in ipairs(args) do
      if arg == "--all-remotes" then
        cmd = cmd.args("--all-remotes")
      elseif arg:match("^%-%-remote=(.+)$") then
        cmd = cmd.args("--remote", arg:match("^%-%-remote=(.+)$"))
      elseif arg:match("^%-%-branch=(.+)$") then
        cmd = cmd.args("-b", arg:match("^%-%-branch=(.+)$"))
      end
    end

    notification.info("Fetching...")
    local result = cmd.call({ await = true })

    if result.code == 0 then
      notification.info("Fetch complete")
    else
      notification.error("Fetch failed: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

return M
