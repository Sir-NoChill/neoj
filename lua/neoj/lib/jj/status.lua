local Path = require("plenary.path")
local jj = require("neoj.lib.jj")
local config = require("neoj.config")
local util = require("neoj.lib.util")
local Collection = require("neoj.lib.collection")
local logger = require("neoj.logger")

---@class StatusItem
---@field mode string Mode character: M (modified), A (added), D (deleted), R (renamed)
---@field diff Diff
---@field absolute_path string
---@field escaped_path string
---@field original_name string|nil For renamed files
---@field name string
---@field first number
---@field last number
---@field oid string|nil optional object id
---@field commit CommitLogEntry|nil optional commit
---@field folded boolean|nil
---@field hunks Hunk[]|nil

---@class NeojStatus
local M = {}

---Create a StatusItem from parsed jj status output
---@param section string Section name ("working_copy" or "untracked")
---@param cwd string Working directory path
---@param file StatusItem|nil Previous file data (for caching diffs)
---@param mode string Status mode (M/A/D/R/?)
---@param name string File path
---@param original_name string|nil Original name for renamed files
---@return StatusItem
local function update_file(section, cwd, file, mode, name, original_name)
  local absolute_path = Path:new(cwd, name):absolute()
  local escaped_path = vim.fn.fnameescape(vim.fn.fnamemodify(absolute_path, ":~:."))

  local item = { ---@type StatusItem
    mode = mode,
    name = name,
    original_name = original_name,
    absolute_path = absolute_path,
    escaped_path = escaped_path,
  }

  if file and rawget(file, "diff") then
    item.diff = file.diff
  else
    jj.diff.build(section, item)
  end

  return item
end

---Cache existing items and invalidate diffs when filter matches
---@param state table Repository state
---@param section string Section name
---@param filter ItemFilter Filter for selective updates
---@return table Keyed by filename
local function item_collection(state, section, filter)
  local items = state[section].items or {}
  for _, item in ipairs(items) do
    if filter and filter:accepts(section, item.name) then
      logger.debug(("[JJ STATUS] Invalidating cached diff for: %s"):format(item.name))
      item.diff = nil
    end
  end

  return Collection.new(items):key_by("name")
end

---Parse `jj status` output and update repository state
---@param state table Repository state to update
---@param filter ItemFilter|nil Filter for selective updates
local function update_status(state, filter)
  local old_files = {
    working_copy = item_collection(state, "working_copy", filter),
    untracked = item_collection(state, "untracked", filter),
  }

  state.working_copy.items = {}
  state.untracked.items = {}

  local result = jj.cli.status.call({ hidden = true, await = true })

  if result.code ~= 0 then
    logger.error("[JJ STATUS] Failed to get status: " .. table.concat(result.stderr or {}, "\n"))
    return
  end

  local in_working_copy = false

  for _, line in ipairs(result.stdout) do
    if line:match("^Working copy changes:") then
      in_working_copy = true
    elseif line:match("^Working copy%s*:") or line:match("^Parent commit") or line == "" then
      in_working_copy = false
    elseif in_working_copy then
      -- Renamed files: "R {old => new}"  or  "R old → new"
      local renamed_new = line:match("^R%s+{.* => (.*)}%s*$")
      local renamed_old = line:match("^R%s+{(.*) => .*}%s*$")
      if not renamed_new then
        renamed_old, renamed_new = line:match("^R%s+(.+) → (.+)$")
      end

      if renamed_new then
        renamed_new = vim.trim(renamed_new)
        renamed_old = vim.trim(renamed_old)
        table.insert(
          state.working_copy.items,
          update_file("working_copy", state.workspace_root, old_files.working_copy[renamed_new], "R", renamed_new, renamed_old)
        )
      else
        local mode, path = line:match("^([MADC])%s+(.+)$")
        if mode and path then
          path = vim.trim(path)
          table.insert(
            state.working_copy.items,
            update_file("working_copy", state.workspace_root, old_files.working_copy[path], mode, path)
          )
        end
      end
    end
  end

  logger.debug(
    string.format(
      "[JJ STATUS] Parsed %d working copy items, %d untracked items",
      #state.working_copy.items,
      #state.untracked.items
    )
  )
end

---Gets info about the working copy change (@ in jj)
---Parses jj log output using template from config
---@return table|nil {change_id: string, commit_id: string, description: string, is_empty: boolean, has_conflicts: boolean}
function M.current_change()
  logger.debug("[JJ STATUS] Getting current change info")

  local result = jj.cli.log
    .revisions("@")
    .template(config.values.jj_templates.current)
    .no_graph
    .call({ hidden = true, await = true })

  if result.code ~= 0 then
    logger.error(string.format("[JJ STATUS] Failed to get current change: %s", table.concat(result.stderr or {}, "\n")))
    return nil
  end

  if not result.stdout or #result.stdout == 0 then
    logger.warn("[JJ STATUS] No output from jj log command")
    return nil
  end

  local output = table.concat(result.stdout, "\n")
  local parts = vim.split(output, "\x1f", { plain = true, trimempty = false })

  local change_id = parts[1] and vim.trim(parts[1]) or nil
  local commit_id = parts[2] and vim.trim(parts[2]) or nil
  local description = parts[3] and vim.trim(parts[3]) or "(no description)"

  -- Determine is_empty from jj status output
  local is_empty = true
  local has_conflicts = false

  local status_result = jj.cli.status.call({ hidden = true, await = true })
  if status_result.code == 0 then
    for _, line in ipairs(status_result.stdout) do
      if line:match("^Working copy changes:") then
        is_empty = false
      end
      if line:match("conflict") or line:match("Conflict") then
        has_conflicts = true
      end
    end
  end

  logger.debug(string.format("[JJ STATUS] Parsed current change: %s (%s)", change_id or "nil", description))

  return {
    change_id = change_id,
    commit_id = commit_id,
    description = description,
    is_empty = is_empty,
    has_conflicts = has_conflicts,
  }
end

M.register = function(meta)
  meta.update_status = update_status
end

return M
