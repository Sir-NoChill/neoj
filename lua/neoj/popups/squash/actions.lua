local M = {}

local jj = require("neoj.lib.jj")
local input = require("neoj.lib.input")
local notification = require("neoj.lib.notification")
local a = require("plenary.async")

---Squash current change into parent
---@param popup PopupData
function M.squash(popup)
  return a.void(function()
    if not input.get_permission("Squash current change into parent?") then
      return
    end

    local result = jj.cli.squash.call({ await = true })
    if result.code == 0 then
      notification.info("Squashed into parent")
    else
      notification.error("Squash failed: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

---Squash with a custom message for the destination
---@param popup PopupData
function M.squash_with_message(popup)
  return a.void(function()
    local message = input.get_user_input("Description for squash destination: ")
    if not message or message == "" then
      return
    end

    local result = jj.cli.squash.message(message).call({ await = true })
    if result.code == 0 then
      notification.info("Squashed into parent with message")
    else
      notification.error("Squash failed: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

return M
