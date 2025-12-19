local M = {}

local jj = require("neoj.lib.jj")
local input = require("neoj.lib.input")
local notification = require("neoj.lib.notification")
local a = require("plenary.async")

---Describe the current (or specified) change
---@param popup PopupData
function M.describe(popup)
  return a.void(function()
    local args = popup:get_arguments()
    local message = popup.state.env.message
    local revision = popup.state.env.revision or "@"

    -- Check for -m option
    for i, arg in ipairs(args) do
      if arg:match("^%-%-message=(.+)$") then
        message = arg:match("^%-%-message=(.+)$")
      elseif arg == "-m" and args[i + 1] then
        message = args[i + 1]
      end
      if arg:match("^%-%-revision=(.+)$") then
        revision = arg:match("^%-%-revision=(.+)$")
      elseif arg == "-r" and args[i + 1] then
        revision = args[i + 1]
      end
    end

    if not message or message == "" then
      message = input.get_user_input("Description: ")
      if not message or message == "" then
        notification.warn("Describe aborted - no message provided")
        return
      end
    end

    local result = jj.cli.describe
      .revision(revision)
      .message(message)
      .call({ await = true })

    if result.code == 0 then
      notification.info("Described change")
    else
      notification.error("Describe failed: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

---Describe the current change, then create a new empty change
---@param popup PopupData
function M.describe_and_new(popup)
  return a.void(function()
    local message = input.get_user_input("Description: ")
    if not message or message == "" then
      notification.warn("Describe aborted - no message provided")
      return
    end

    local result = jj.cli.describe.message(message).call({ await = true })
    if result.code ~= 0 then
      notification.error("Describe failed: " .. table.concat(result.stderr or {}, "\n"))
      return
    end

    local new_result = jj.cli.new.call({ await = true })
    if new_result.code == 0 then
      notification.info("Described and created new change")
    else
      notification.error("New change failed: " .. table.concat(new_result.stderr or {}, "\n"))
    end
  end)
end

---Create a new empty change
---@param popup PopupData
function M.new_change(popup)
  return a.void(function()
    local result = jj.cli.new.call({ await = true })

    if result.code == 0 then
      notification.info("Created new change")
    else
      notification.error("New change failed: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

---Create a new change with a description
---@param popup PopupData
function M.new_change_with_message(popup)
  return a.void(function()
    local message = input.get_user_input("Description for new change: ")
    if not message or message == "" then
      notification.warn("Aborted - no message provided")
      return
    end

    local result = jj.cli.new.message(message).call({ await = true })

    if result.code == 0 then
      notification.info("Created new change")
    else
      notification.error("New change failed: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

return M
