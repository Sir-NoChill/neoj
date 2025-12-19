local Buffer = require("neoj.lib.buffer")
local ui = require("neoj.buffers.reflog_view.ui")
local config = require("neoj.config")
local status_maps = require("neoj.config").get_reversed_status_maps()
local jj = require("neoj.lib.jj")

---@class ReflogViewBuffer
---@field buffer Buffer
---@field entries table[]
local M = {}
M.__index = M

---@return ReflogViewBuffer
function M.new()
  -- Get JJ operation log as reflog equivalent
  local result = jj.cli.log.revisions("::@").no_graph.limit(50)
    .template(config.values.jj_templates.log)
    .call({ hidden = true, await = true, trim = true })

  local entries = {}
  if result.code == 0 then
    for _, line in ipairs(result.stdout) do
      if line ~= "" then
        local parts = vim.split(line, "\x1f", { plain = true, trimempty = false })
        table.insert(entries, {
          change_id = parts[1] and vim.trim(parts[1]) or "",
          commit_id = parts[2] and vim.trim(parts[2]) or "",
          message = parts[3] and vim.trim(parts[3]) or "(no description)",
        })
      end
    end
  end

  local instance = {
    entries = entries,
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
    name = "NeojReflogView",
    filetype = "NeojReflogView",
    kind = config.values.reflog_view and config.values.reflog_view.kind or "tab",
    status_column = not config.values.disable_signs and "" or nil,
    mappings = {
      n = {
        ["<esc>"] = function()
          self:close()
        end,
        [status_maps["Close"]] = function()
          self:close()
        end,
      },
    },
    render = function()
      return ui.ReflogView(self.entries)
    end,
  }

  return self
end

return M
