local M = {}

local jj = require("neoj.lib.jj")
local input = require("neoj.lib.input")
local notification = require("neoj.lib.notification")
local a = require("plenary.async")

---Create a new bookmark
---@param popup PopupData
function M.create(popup)
  return a.void(function()
    local name = input.get_user_input("Bookmark name: ")
    if not name or name == "" then
      return
    end

    local result = jj.bookmark.create(name)
    if result.code == 0 then
      notification.info("Created bookmark: " .. name)
    else
      notification.error("Failed to create bookmark: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

---Delete a bookmark
---@param popup PopupData
function M.delete(popup)
  return a.void(function()
    local bookmarks = jj.bookmark.get_all_bookmarks()
    if #bookmarks == 0 then
      notification.warn("No bookmarks to delete")
      return
    end

    local name = input.get_user_input("Delete bookmark: ")
    if not name or name == "" then
      return
    end

    if not input.get_permission("Delete bookmark '" .. name .. "'?") then
      return
    end

    local result = jj.bookmark.delete(name)
    if result.code == 0 then
      notification.info("Deleted bookmark: " .. name)
    else
      notification.error("Failed to delete bookmark: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

---Move bookmark to a different revision
---@param popup PopupData
function M.move(popup)
  return a.void(function()
    local name = input.get_user_input("Move bookmark: ")
    if not name or name == "" then
      return
    end

    local revset = input.get_user_input("Move to revision: ", { default = "@" })
    if not revset or revset == "" then
      return
    end

    local result = jj.bookmark.move(name, revset)
    if result.code == 0 then
      notification.info("Moved bookmark '" .. name .. "' to " .. revset)
    else
      notification.error("Failed to move bookmark: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

---Rename a bookmark
---@param popup PopupData
function M.rename(popup)
  return a.void(function()
    local old_name = input.get_user_input("Rename bookmark: ")
    if not old_name or old_name == "" then
      return
    end

    local new_name = input.get_user_input("New name: ")
    if not new_name or new_name == "" then
      return
    end

    local result = jj.bookmark.rename(old_name, new_name)
    if result.code == 0 then
      notification.info("Renamed bookmark '" .. old_name .. "' to '" .. new_name .. "'")
    else
      notification.error("Failed to rename bookmark: " .. table.concat(result.stderr or {}, "\n"))
    end
  end)
end

return M
