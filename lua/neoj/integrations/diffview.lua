-- Diffview.nvim integration for JJ repositories
--
-- For colocated repos (jj git init --colocate), diffview's git adapter
-- works natively since there's a .git directory alongside .jj.
--
-- For non-colocated repos, we export the git backend and use that.

local M = {}

local notification = require("neoj.lib.notification")
local logger = require("neoj.logger")

---Check if diffview.nvim is available
---@return boolean
local function has_diffview()
  local ok = pcall(require, "diffview")
  return ok
end

---Check if the current repo is colocated (has both .jj and .git)
---@return boolean
local function is_colocated()
  local repo = require("neoj.lib.jj.repository").instance()
  if not repo then
    return false
  end

  local git_dir = repo.workspace_root .. "/.git"
  return vim.fn.isdirectory(git_dir) == 1
end

---Open diffview for the current working copy changes
---For colocated repos, this uses diffview's native git support
function M.open(section_name, item_name)
  if not has_diffview() then
    notification.warn("diffview.nvim is not installed")
    return
  end

  if not is_colocated() then
    notification.warn("Diffview requires a colocated git repository (jj git init --colocate)")
    return
  end

  logger.debug("[DIFFVIEW] Opening diffview")

  -- For colocated repos, diffview works natively with git
  -- JJ keeps the git index in sync, so diffview sees the right state
  local ok, err = pcall(function()
    if section_name and item_name then
      -- Open diff for specific file
      vim.cmd("DiffviewOpen -- " .. item_name)
    else
      -- Open diff for all working copy changes
      vim.cmd("DiffviewOpen")
    end
  end)

  if not ok then
    logger.warn("[DIFFVIEW] Failed to open: " .. tostring(err))
    notification.error("Failed to open diffview: " .. tostring(err))
  end
end

---Close any open diffview
function M.close()
  if has_diffview() then
    pcall(vim.cmd, "DiffviewClose")
  end
end

return M
