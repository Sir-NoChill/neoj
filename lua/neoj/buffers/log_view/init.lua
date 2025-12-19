local Buffer = require("neoj.lib.buffer")
local ui = require("neoj.buffers.log_view.ui")
local config = require("neoj.config")
local popups = require("neoj.popups")
local status_maps = require("neoj.config").get_reversed_status_maps()
local CommitViewBuffer = require("neoj.buffers.commit_view")
local util = require("neoj.lib.util")
local a = require("plenary.async")
local jj = require("neoj.lib.jj")

---@class LogViewBuffer
---@field commits CommitLogEntry[]
---@field buffer Buffer
---@field header string
---@field fetch_func fun(offset: number): CommitLogEntry[]
---@field refresh_lock Semaphore
local M = {}
M.__index = M

---@param commits CommitLogEntry[]
---@param fetch_func fun(offset: number): CommitLogEntry[]
---@param header string
---@return LogViewBuffer
function M.new(commits, fetch_func, header)
  local instance = {
    commits = commits or {},
    fetch_func = fetch_func,
    buffer = nil,
    refresh_lock = a.control.Semaphore.new(1),
    header = header or "Log",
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
    return
  end

  M.instance = self

  self.buffer = Buffer.create {
    name = "NeojLogView",
    filetype = "NeojLogView",
    kind = config.values.log_view.kind,
    context_highlight = false,
    header = self.header,
    scroll_header = false,
    active_item_highlight = true,
    status_column = not config.values.disable_signs and "" or nil,
    mappings = {
      n = {
        [popups.mapping_for("DescribePopup")] = popups.open("describe"),
        [popups.mapping_for("BookmarkPopup")] = popups.open("bookmark"),
        [popups.mapping_for("SquashPopup")] = popups.open("squash"),
        [popups.mapping_for("PushPopup")] = popups.open("jj_push"),
        [popups.mapping_for("FetchPopup")] = popups.open("jj_fetch"),
        [status_maps["YankSelected"]] = function()
          local yank = self.buffer.ui:get_yankable_under_cursor()
          if yank then
            yank = string.format("'%s'", yank)
            vim.cmd.let("@+=" .. yank)
            vim.cmd.echo(yank)
          else
            vim.cmd("echo ''")
          end
        end,
        ["<esc>"] = require("neoj.lib.ui.helpers").close_topmost(self),
        [status_maps["Close"]] = require("neoj.lib.ui.helpers").close_topmost(self),
        [status_maps["GoToFile"]] = function()
          local yank = self.buffer.ui:get_yankable_under_cursor()
          if yank then
            CommitViewBuffer.new(yank):open()
          end
        end,
        [status_maps["OpenOrScrollDown"]] = function()
          local yank = self.buffer.ui:get_yankable_under_cursor()
          if yank then
            CommitViewBuffer.open_or_scroll_down(yank)
          end
        end,
        [status_maps["OpenOrScrollUp"]] = function()
          local yank = self.buffer.ui:get_yankable_under_cursor()
          if yank then
            CommitViewBuffer.open_or_scroll_up(yank)
          end
        end,
        ["+"] = a.void(function()
          local permit = self.refresh_lock:acquire()

          if self.fetch_func then
            self.commits = util.merge(self.commits, self.fetch_func(#self.commits))
            self.buffer.ui:render(unpack(ui.View(self.commits)))
          end

          permit:forget()
        end),
        ["<tab>"] = function()
          pcall(vim.cmd, "normal! za")
        end,
        ["j"] = function()
          if vim.v.count > 0 then
            vim.cmd("norm! " .. vim.v.count .. "j")
          else
            vim.cmd("norm! j")
          end
        end,
        ["k"] = function()
          if vim.v.count > 0 then
            vim.cmd("norm! " .. vim.v.count .. "k")
          else
            vim.cmd("norm! k")
          end
        end,
      },
    },
    render = function()
      return ui.View(self.commits)
    end,
    after = function(buffer)
      buffer:move_cursor(2)
    end,
  }
end

return M
