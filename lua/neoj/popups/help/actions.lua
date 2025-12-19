local M = {}

local util = require("neoj.lib.util")
local NONE = function() end

local status_mappings = require("neoj.config").get_reversed_status_maps()
local popup_mappings = require("neoj.config").get_reversed_popup_maps()

local function present(commands)
  local presenter = util.map(commands, function(command)
    local cmd, name, fn = unpack(command)

    --- Handle the longer table mapping form (mode, func, esc)
    if type(fn) == "table" then
      fn = fn[2]
    end

    local keymap = status_mappings[cmd]
    if not keymap or keymap == "<nop>" then
      keymap = popup_mappings[cmd]
    end

    if type(keymap) == "table" and next(keymap) then
      -- HACK: Remove "za" as listed keymap for toggle action.
      table.sort(keymap)
      if name == "Toggle" and keymap[2] == "za" then
        table.remove(keymap, 2)
      end

      return { { name = name, keys = keymap, cmp = table.concat(keymap):lower(), fn = fn } }
    else
      return { { name = name, keys = {}, cmp = "", fn = fn } }
    end
  end)

  presenter = util.flatten(presenter)

  table.sort(presenter, function(a, b)
    return a.cmp < b.cmp
  end)

  return presenter
end

M.popups = function(env)
  local popups = require("neoj.popups")
  local items = {
    {
      "CommandHistory",
      "History",
      function()
        require("neoj.buffers.command_history"):new():show()
      end,
    },
    { "DescribePopup", "Describe", popups.open("describe") },
    { "BookmarkPopup", "Bookmark", popups.open("bookmark") },
    { "SquashPopup", "Squash", popups.open("squash") },
    { "PushPopup", "Push", popups.open("jj_push") },
    { "FetchPopup", "Fetch", popups.open("jj_fetch") },
  }

  return present(items)
end

M.actions = function()
  return present {
    { "Discard", "Discard", NONE },
  }
end

M.essential = function()
  return present {
    {
      "RefreshBuffer",
      "Refresh",
      function()
        local status = require("neoj.buffers.status")
        if status.is_open() then
          status.instance():dispatch_refresh(nil, "user_refresh")
        end
      end,
    },
    { "GoToFile", "Go to file", NONE },
    { "Toggle", "Toggle", NONE },
  }
end

return M
