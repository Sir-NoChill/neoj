local M = {}

local jj = require("neoj.lib.jj")
local input = require("neoj.lib.input")
local notification = require("neoj.lib.notification")
local a = require("plenary.async")

---Push all tracked bookmarks
---@param popup PopupData
function M.push(popup)
  return a.void(function()
    local args = popup:get_arguments()
    local cmd = jj.cli.git.push

    for _, arg in ipairs(args) do
      if arg == "--all" then
        cmd = cmd.args("--all")
      elseif arg == "--deleted" then
        cmd = cmd.args("--deleted")
      elseif arg == "--dry-run" then
        cmd = cmd.args("--dry-run")
      elseif arg:match("^%-%-remote=(.+)$") then
        cmd = cmd.args("--remote", arg:match("^%-%-remote=(.+)$"))
      end
    end

    notification.info("Pushing...")
    local result = cmd.call({ await = true })

    if result.code == 0 then
      notification.info("Push complete")
    else
      notification.error("Push failed: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

---Push a specific bookmark
---@param popup PopupData
function M.push_bookmark(popup)
  return a.void(function()
    local bookmark = input.get_user_input("Push bookmark: ")
    if not bookmark or bookmark == "" then
      return
    end

    notification.info("Pushing bookmark: " .. bookmark)
    local result = jj.cli.git.push.args("-b", bookmark).call({ await = true })

    if result.code == 0 then
      notification.info("Pushed bookmark: " .. bookmark)
    else
      notification.error("Push failed: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

return M
