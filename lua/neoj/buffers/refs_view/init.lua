local Buffer = require("neoj.lib.buffer")
local config = require("neoj.config")
local ui = require("neoj.buffers.refs_view.ui")
local status_maps = require("neoj.config").get_reversed_status_maps()
local jj = require("neoj.lib.jj")

---@class RefsViewBuffer
---@field buffer Buffer
local M = {}
M.__index = M

---@return RefsViewBuffer
function M.new()
  local bookmarks = jj.bookmark.get_bookmark_info()

  local instance = {
    bookmarks = bookmarks,
    buffer = nil,
  }

  setmetatable(instance, M)
  return instance
end

function M:close()
  if self.buffer then
    self.buffer:close()
    self.buffer = nil
  end

  M.instance = nil
end

---@return boolean
function M.is_open()
  return (M.instance and M.instance.buffer and M.instance.buffer:is_visible()) == true
end

function M:open()
  if M.is_open() then
    M.instance.buffer:focus()
    return self
  end

  M.instance = self

  self.buffer = Buffer.create {
    name = "NeojRefsView",
    filetype = "NeojRefsView",
    kind = config.values.refs_view and config.values.refs_view.kind or "tab",
    status_column = not config.values.disable_signs and "" or nil,
    mappings = {
      n = {
        ["<esc>"] = function()
          self:close()
        end,
        [status_maps["Close"]] = function()
          self:close()
        end,
        ["<tab>"] = function()
          pcall(vim.cmd, "normal! za")
        end,
      },
    },
    render = function()
      return ui.RefsView(self.bookmarks)
    end,
  }

  return self
end

function M:id()
  return "RefsViewBuffer"
end

function M:redraw()
  if self.buffer then
    self.bookmarks = jj.bookmark.get_bookmark_info()
    self.buffer.ui:render(unpack(ui.RefsView(self.bookmarks)))
  end
end

return M
