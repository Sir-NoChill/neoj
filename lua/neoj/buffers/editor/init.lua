local Buffer = require("neoj.lib.buffer")
local config = require("neoj.config")
local input = require("neoj.lib.input")
local util = require("neoj.lib.util")
local logger = require("neoj.logger")
local process = require("neoj.process")

local pad = util.pad_right

---@class EditorBuffer
---@field filename string filename of buffer
---@field on_unload function callback invoked when buffer is unloaded
---@field buffer Buffer
local M = {}

--- Creates a new EditorBuffer
---@param filename string the filename of buffer
---@param on_unload function the event dispatched on buffer unload
---@param show_diff boolean|nil (unused in JJ, kept for API compat)
---@return EditorBuffer
function M.new(filename, on_unload, show_diff)
  local instance = {
    filename = filename,
    on_unload = on_unload,
    buffer = nil,
  }

  setmetatable(instance, { __index = M })

  return instance
end

function M:open(kind)
  assert(kind, "Editor must specify a kind")
  logger.debug("[EDITOR] Opening editor as " .. kind)

  local mapping = config.get_reversed_commit_editor_maps()
  local mapping_I = config.get_reversed_commit_editor_maps_I()
  local aborted = false

  self.buffer = Buffer.create {
    name = self.filename,
    filetype = "jjdescribe",
    load = true,
    spell_check = config.values.commit_editor.spell_check,
    buftype = "",
    kind = kind,
    modifiable = true,
    disable_line_numbers = config.values.disable_line_numbers,
    disable_relative_line_numbers = config.values.disable_relative_line_numbers,
    status_column = not config.values.disable_signs and "" or nil,
    readonly = false,
    autocmds = {
      ["QuitPre"] = function()
        -- For :wq compatibility — just write and let on_detach handle cleanup
      end,
    },
    on_detach = function()
      logger.debug("[EDITOR] Cleaning Up")
      if self.on_unload then
        logger.debug("[EDITOR] Running on_unload callback")
        self.on_unload(aborted and 1 or 0)
      end

      process.defer_show_preview_buffers()
      logger.debug("[EDITOR] Done cleaning up")
    end,
    after = function(buffer)
      local padding = util.max_length(util.flatten(vim.tbl_values(mapping)))
      local pad_mapping = function(name)
        return pad(mapping[name] and mapping[name][1] or "<NOP>", padding)
      end

      -- JJ uses "JJ:" as comment prefix in editor
      local comment_char = "JJ:"

      -- stylua: ignore
      local help_lines = {
        comment_char,
        ("%s Commands:"):format(comment_char),
        ("%s   %s Close"):format(comment_char, pad_mapping("Close")),
        ("%s   %s Submit"):format(comment_char, pad_mapping("Submit")),
        ("%s   %s Abort"):format(comment_char, pad_mapping("Abort")),
      }

      help_lines = util.filter_map(help_lines, function(line)
        if not line:match("<NOP>") then
          return line
        end
      end)

      -- Append help at end of buffer
      local last_line = vim.fn.line("$")
      buffer:set_lines(last_line, last_line, false, help_lines)
      buffer:write()
      buffer:move_cursor(1)

      -- Start insert mode if configured
      local disable_insert = config.values.disable_insert_on_commit
      if
        (disable_insert == "auto" and vim.fn.prevnonblank(".") ~= vim.fn.line("."))
        or not disable_insert
      then
        vim.cmd(":startinsert")
      end
    end,
    mappings = {
      i = {
        [mapping_I["Submit"]] = function(buffer)
          logger.debug("[EDITOR] Action I: Submit")
          vim.cmd.stopinsert()
          buffer:write()
          buffer:close(true)
        end,
        [mapping_I["Abort"]] = function(buffer)
          logger.debug("[EDITOR] Action I: Abort")
          vim.cmd.stopinsert()
          aborted = true
          buffer:write()
          buffer:close(true)
        end,
      },
      n = {
        [mapping["Close"]] = function(buffer)
          logger.debug("[EDITOR] Action N: Close")
          if buffer:get_option("modified") and not input.get_confirmation("Save changes?") then
            aborted = true
          end
          buffer:write()
          buffer:close(true)
        end,
        [mapping["Submit"]] = function(buffer)
          logger.debug("[EDITOR] Action N: Submit")
          buffer:write()
          buffer:close(true)
        end,
        [mapping["Abort"]] = function(buffer)
          logger.debug("[EDITOR] Action N: Abort")
          aborted = true
          buffer:write()
          buffer:close(true)
        end,
        ["ZZ"] = function(buffer)
          logger.debug("[EDITOR] Action N: ZZ (submit)")
          buffer:write()
          buffer:close(true)
        end,
        ["ZQ"] = function(buffer)
          logger.debug("[EDITOR] Action N: ZQ (abort)")
          aborted = true
          buffer:write()
          buffer:close(true)
        end,
      },
    },
  }
end

return M
