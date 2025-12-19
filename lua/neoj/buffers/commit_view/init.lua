local Buffer = require("neoj.lib.buffer")
local parser = require("neoj.buffers.commit_view.parsing")
local ui = require("neoj.buffers.commit_view.ui")
local jj = require("neoj.lib.jj")
local config = require("neoj.config")
local popups = require("neoj.popups")
local commit_view_maps = require("neoj.config").get_reversed_commit_view_maps()
local status_maps = require("neoj.config").get_reversed_status_maps()
local notification = require("neoj.lib.notification")
local jump = require("neoj.lib.jump")
local util = require("neoj.lib.util")

local api = vim.api

---@class CommitInfo
---@field oid string Full commit hash
---@field change_id string JJ change ID
---@field author_email string
---@field author_name string
---@field author_date string
---@field commit_arg string The commit argument passed to `jj show`
---@field committer_name string
---@field committer_email string
---@field committer_date string
---@field description table
---@field diffs Diff[]

---@class CommitOverview
---@field summary string
---@field files CommitOverviewFile[]

---@class CommitOverviewFile
---@field path string
---@field changes string
---@field insertions string
---@field deletions string

--- @class CommitViewBuffer
--- @field commit_info CommitInfo
--- @field commit_overview CommitOverview
--- @field buffer Buffer
local M = {
  instance = nil,
}

---Parse jj show header into CommitInfo
---@param lines string[]
---@return CommitInfo, number header_end_line
local function parse_show_header(lines)
  local info = {
    oid = "",
    change_id = "",
    author_name = "",
    author_email = "",
    author_date = "",
    committer_name = "",
    committer_email = "",
    committer_date = "",
    description = {},
    diffs = {},
    commit_arg = "",
  }

  local header_end = 1
  local in_description = false

  for i, line in ipairs(lines) do
    if line:match("^Commit ID: ") then
      info.oid = line:match("^Commit ID: (.+)$")
    elseif line:match("^Change ID: ") then
      info.change_id = line:match("^Change ID: (.+)$")
    elseif line:match("^Author%s*: ") then
      local author_str = line:match("^Author%s*: (.+)$")
      info.author_name = author_str:match("^(.-)%s*<") or author_str
      info.author_email = author_str:match("<(.-)>") or ""
      info.author_date = author_str:match("%((.-)%)$") or ""
    elseif line:match("^Committer%s*: ") then
      local committer_str = line:match("^Committer%s*: (.+)$")
      info.committer_name = committer_str:match("^(.-)%s*<") or committer_str
      info.committer_email = committer_str:match("<(.-)>") or ""
      info.committer_date = committer_str:match("%((.-)%)$") or ""
    elseif line:match("^diff %-%-git") then
      header_end = i
      break
    elseif line == "" and not in_description then
      in_description = true
    elseif in_description then
      table.insert(info.description, vim.trim(line))
    end

    header_end = i
  end

  return info, header_end
end

---Parse diffs from jj show --git output
---@param lines string[]
---@param start_idx number
---@return Diff[]
local function parse_show_diffs(lines, start_idx)
  local diffs = {}
  local current_diff_lines = {}
  local diff_parser = require("neoj.lib.jj.diff")

  for i = start_idx, #lines do
    local line = lines[i]
    if line:match("^diff %-%-git") and #current_diff_lines > 0 then
      local parsed = diff_parser.parse(current_diff_lines, {})
      table.insert(diffs, parsed)
      current_diff_lines = {}
    end
    table.insert(current_diff_lines, line)
  end

  if #current_diff_lines > 0 then
    local parsed = diff_parser.parse(current_diff_lines, {})
    table.insert(diffs, parsed)
  end

  return diffs
end

---Creates a new CommitViewBuffer
---@param commit_id string the change ID or commit ID
---@param filter? string[] Filter diffs to filepaths in table
---@return CommitViewBuffer
function M.new(commit_id, filter)
  -- Get full show output with git-format diffs
  local show_result = jj.cli.show.git.revision(commit_id).call({ hidden = true, await = true, trim = false })
  local show_lines = show_result.stdout

  local commit_info, header_end = parse_show_header(show_lines)
  commit_info.commit_arg = commit_id

  -- Parse diffs from the rest of the output
  commit_info.diffs = parse_show_diffs(show_lines, header_end)

  -- Get stat overview
  local stat_result = jj.cli.show.stat.revision(commit_id).call({ hidden = true, await = true })
  local commit_overview = parser.parse_commit_overview(stat_result.stdout)

  local instance = {
    item_filter = filter,
    commit_info = commit_info,
    commit_overview = commit_overview,
    commit_signature = {},
    buffer = nil,
  }

  setmetatable(instance, { __index = M })

  return instance
end

function M:close()
  if self.buffer then
    self.buffer:close()
    self.buffer = nil
  end

  M.instance = nil
end

---@return string
function M.current_oid()
  if M.is_open() then
    return M.instance.commit_info.oid
  else
    return "null-oid"
  end
end

function M.open_or_run_in_window(commit_id, filter, cmd)
  assert(commit_id, "commit id cannot be nil")

  if M.is_open() and M.instance.commit_info.commit_arg == commit_id then
    M.instance.buffer:win_exec(cmd)
  else
    M:close()
    local cw = api.nvim_get_current_win()
    M.new(commit_id, filter):open()
    api.nvim_set_current_win(cw)
  end
end

function M.open_or_scroll_down(commit_id, filter)
  M.open_or_run_in_window(commit_id, filter, "normal! " .. vim.keycode("<c-d>"))
end

function M.open_or_scroll_up(commit_id, filter)
  M.open_or_run_in_window(commit_id, filter, "normal! " .. vim.keycode("<c-u>"))
end

---@return boolean
function M.is_open()
  return (M.instance and M.instance.buffer and M.instance.buffer:is_visible()) == true
end

function M:update(commit_id, filter)
  assert(commit_id, "commit id cannot be nil")

  local show_result = jj.cli.show.git.revision(commit_id).call({ hidden = true, await = true, trim = false })
  local show_lines = show_result.stdout

  local commit_info, header_end = parse_show_header(show_lines)
  commit_info.commit_arg = commit_id
  commit_info.diffs = parse_show_diffs(show_lines, header_end)

  local stat_result = jj.cli.show.stat.revision(commit_id).call({ hidden = true, await = true })
  local commit_overview = parser.parse_commit_overview(stat_result.stdout)

  self.item_filter = filter
  self.commit_info = commit_info
  self.commit_overview = commit_overview

  self.buffer.ui:render(
    unpack(ui.CommitView(self.commit_info, self.commit_overview, self.commit_signature, self.item_filter))
  )

  self.buffer:win_call(vim.cmd, "normal! gg")
end

---@param c Component
---@return boolean
local function is_jumpable_hunk_line_component(c)
  return c.options.line_hl == "NeojDiffContext"
    or c.options.line_hl == "NeojDiffAdd"
    or c.options.line_hl == "NeojDiffDelete"
end

function M:open(kind)
  kind = kind or config.values.commit_view.kind

  M.instance = self

  self.buffer = Buffer.create {
    name = "NeojCommitView",
    filetype = "NeojCommitView",
    kind = kind,
    status_column = not config.values.disable_signs and "" or nil,
    context_highlight = not config.values.disable_context_highlighting,
    autocmds = {
      ["WinLeave"] = function()
        if self.buffer and self.buffer.kind == "floating" then
          self:close()
        end
      end,
    },
    mappings = {
      n = {
        ["<cr>"] = function()
          local c = self.buffer.ui:get_component_under_cursor(function(c)
            return c.options.highlight == "NeojFilePath" or is_jumpable_hunk_line_component(c)
          end)

          if not c then
            return
          end

          if is_jumpable_hunk_line_component(c) then
            local hunk_component = c.parent.parent
            local hunk = hunk_component.options.hunk
            local path = vim.trim(hunk.file)
            if path ~= "" then
              local line = self.buffer:cursor_line()
              local offset = line - hunk_component.position.row_start
              local location = jump.translate_hunk_location(hunk, offset)
              if location then
                jump.goto_file_at(path, { location.new, 0 })
              end
            end
            return
          end

          local selected_path = vim.fn.trim(c.value)
          local diff_headers = {}
          local function find_diff_headers(layout)
            if layout.children then
              for _, val in pairs(layout.children) do
                find_diff_headers(val)
              end
            else
              if layout.options.line_hl == "NeojDiffHeader" then
                diff_headers[vim.fn.trim(layout.value)] = layout:row_range_abs()
              end
            end
          end

          find_diff_headers(self.buffer.ui.layout)

          for path, line_nr in pairs(diff_headers) do
            local path_norm = path
            for _, k in ipairs { "modified", "renamed", "new file", "deleted file" } do
              if vim.startswith(path_norm, k .. " ") then
                path_norm = string.sub(path_norm, string.len(k) + 2)
                break
              end
            end
            path_norm = path_norm:gsub(" %-> ", " => ")

            if path_norm == selected_path then
              vim.cmd("normal! m'")
              self.buffer:move_cursor(line_nr)
              break
            end
          end
        end,
        ["{"] = function()
          local function previous_hunk_header(self, line)
            local c = self.buffer.ui:get_component_on_line(line, function(c)
              return c.options.tag == "Diff" or c.options.tag == "Hunk"
            end)

            if c then
              local first, _ = c:row_range_abs()
              if vim.fn.line(".") == first then
                first = previous_hunk_header(self, line - 1)
              end
              return first
            end
          end

          local previous_header = previous_hunk_header(self, vim.fn.line("."))
          if previous_header then
            api.nvim_win_set_cursor(0, { previous_header, 0 })
            vim.cmd("normal! zt")
          end
        end,
        ["}"] = function()
          local c = self.buffer.ui:get_component_under_cursor(function(c)
            return c.options.tag == "Diff" or c.options.tag == "Hunk"
          end)

          if c then
            if c.options.tag == "Diff" then
              self.buffer:move_cursor(vim.fn.line(".") + 1)
            else
              local _, last = c:row_range_abs()
              if last == vim.fn.line("$") then
                self.buffer:move_cursor(last)
              else
                self.buffer:move_cursor(last + 1)
              end
            end
            vim.cmd("normal! zt")
          end
        end,
        [popups.mapping_for("DescribePopup")] = popups.open("describe"),
        [popups.mapping_for("BookmarkPopup")] = popups.open("bookmark"),
        [popups.mapping_for("SquashPopup")] = popups.open("squash"),
        [popups.mapping_for("PushPopup")] = popups.open("jj_push"),
        [popups.mapping_for("FetchPopup")] = popups.open("jj_fetch"),
        [status_maps["Close"]] = function()
          self:close()
        end,
        ["<esc>"] = function()
          self:close()
        end,
        [status_maps["Toggle"]] = function()
          pcall(vim.cmd, "normal! za")
        end,
      },
    },
    render = function()
      return ui.CommitView(self.commit_info, self.commit_overview, self.commit_signature, self.item_filter)
    end,
    after = function()
      vim.cmd("normal! zR")
    end,
  }

  return self
end

return M
