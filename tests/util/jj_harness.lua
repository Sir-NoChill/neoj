local neoj = require("neoj")
local a = require("plenary.async")
local M = {}
local util = require("tests.util.util")

local project_dir = util.project_dir

---Executes a jj command and returns output
---@param cmd string[]
---@return string[]
local function exec(cmd)
  local output = vim.fn.system(cmd)
  local lines = output and vim.split(output, "\n") or {}
  return lines
end

---Sets up a basic jj repository in a temp directory
---@param suffix string|nil Optional suffix for temp dir name
---@return string The path to the jj repository
function M.setup_jj_repo(suffix)
  local workspace_dir = util.create_temp_dir(suffix or "jj-repo")
  vim.api.nvim_set_current_dir(workspace_dir)

  -- Initialize jj repo with git backend
  util.system { "jj", "git", "init", "--colocate" }

  -- Configure user
  util.system { "jj", "config", "set", "--repo", "user.email", "test@neoj-test.test" }
  util.system { "jj", "config", "set", "--repo", "user.name", "Neoj Test" }

  return workspace_dir
end

---Sets up a jj repository with some initial content
---@param suffix string|nil Optional suffix for temp dir name
---@return string The path to the jj repository
function M.setup_jj_repo_with_content(suffix)
  local workspace_dir = M.setup_jj_repo(suffix)

  -- Create initial files
  vim.fn.writefile({ "# Test Repository", "", "This is a test file." }, workspace_dir .. "/README.md")
  vim.fn.writefile({ "local M = {}", "", "return M" }, workspace_dir .. "/init.lua")
  vim.fn.writefile(
    { "function test()", "  print('test')", "end" },
    workspace_dir .. "/module.lua"
  )

  -- Describe the initial change
  util.system { "jj", "describe", "-m", "Initial commit" }

  -- Create a new change to work in
  util.system { "jj", "new" }

  return workspace_dir
end

---Sets up a jj repository with branches (bookmarks)
---@return string The path to the jj repository
function M.setup_jj_repo_with_bookmarks()
  local workspace_dir = M.setup_jj_repo_with_content("jj-bookmarks")

  -- Create a bookmark at the current change
  util.system { "jj", "bookmark", "create", "main" }

  -- Create another change and bookmark
  vim.fn.writefile({ "Feature code" }, workspace_dir .. "/feature.lua")
  util.system { "jj", "describe", "-m", "Add feature" }
  util.system { "jj", "bookmark", "create", "feature" }

  -- Create new working copy
  util.system { "jj", "new" }

  return workspace_dir
end

---Sets up a jj repository with modified files
---@return string The path to the jj repository
function M.setup_jj_repo_with_changes()
  local workspace_dir = M.setup_jj_repo_with_content("jj-changes")

  -- Modify existing file
  vim.fn.writefile({ "local M = { modified = true }", "", "return M" }, workspace_dir .. "/init.lua")

  -- Add new file
  vim.fn.writefile({ "New file content" }, workspace_dir .. "/new.lua")

  -- Delete a file
  vim.fn.delete(workspace_dir .. "/module.lua")

  return workspace_dir
end

---Prepares a jj repository for testing
---Similar to git_harness.prepare_repository but for jj
---@return string The path to the prepared repository
function M.prepare_repository()
  return M.setup_jj_repo_with_content("prepared-jj")
end

---Wrapper for running tests in a prepared jj repository
---@param cb function Callback to execute in the repository context
---@return function Test function for plenary
function M.in_prepared_jj_repo(cb)
  return function()
    local repo_dir = M.prepare_repository()
    require("neoj").setup {}
    cb(repo_dir)
  end
end

---Wrapper for running tests in a clean jj repository
---@param cb function Callback to execute in the repository context
---@return function Test function for plenary
function M.in_clean_jj_repo(cb)
  return function()
    local repo_dir = M.setup_jj_repo("clean-jj")
    cb(repo_dir)
  end
end

---Gets the current working copy change ID
---@return string The change ID
function M.get_current_change_id()
  local result = exec { "jj", "log", "-r", "@", "--no-graph", "-T", "change_id" }
  return vim.trim(result[1] or "")
end

---Gets the current working copy commit ID
---@return string The commit ID
function M.get_current_commit_id()
  local result = exec { "jj", "log", "-r", "@", "--no-graph", "-T", "commit_id" }
  return vim.trim(result[1] or "")
end

---Gets the description of the current change
---@return string The description
function M.get_current_description()
  local result = exec { "jj", "log", "-r", "@", "--no-graph", "-T", "description" }
  return vim.trim(result[1] or "")
end

---Gets all bookmarks in the repository
---@return string[] List of bookmark names
function M.get_bookmarks()
  local result = exec { "jj", "bookmark", "list" }
  local bookmarks = {}
  for _, line in ipairs(result) do
    local name = line:match("^(%S+):")
    if name then
      table.insert(bookmarks, name)
    end
  end
  return bookmarks
end

---Gets jj status output
---@return string[] Status output lines
function M.get_jj_status()
  local result = exec { "jj", "status" }
  return result
end

---Gets jj log output
---@param revset string|nil Revset to query (defaults to ::@)
---@param limit number|nil Number of entries to return
---@return string[] Log output lines
function M.get_jj_log(revset, limit)
  local cmd = { "jj", "log" }
  if revset then
    table.insert(cmd, "-r")
    table.insert(cmd, revset)
  end
  if limit then
    table.insert(cmd, "-n")
    table.insert(cmd, tostring(limit))
  end
  local result = exec(cmd)
  return result
end

---Gets diff for current change
---@param file string|nil Specific file to diff
---@return string[] Diff output lines
function M.get_jj_diff(file)
  local cmd = { "jj", "diff", "--git" }
  if file then
    table.insert(cmd, "--")
    table.insert(cmd, file)
  end
  local result = exec(cmd)
  return result
end

---Creates a file with content
---@param path string File path relative to cwd
---@param content string[]|string File content (lines or single string)
function M.write_file(path, content)
  if type(content) == "string" then
    content = { content }
  end
  vim.fn.writefile(content, path)
end

---Modifies a file with new content
---@param path string File path relative to cwd
---@param content string[]|string New file content
function M.modify_file(path, content)
  M.write_file(path, content)
end

---Deletes a file
---@param path string File path relative to cwd
function M.delete_file(path)
  vim.fn.delete(path)
end

---Describes the current change
---@param message string Description message
function M.describe_change(message)
  util.system { "jj", "describe", "-m", message }
end

---Creates a new change
---@param message string|nil Optional description for the new change
function M.new_change(message)
  if message then
    util.system { "jj", "new", "-m", message }
  else
    util.system { "jj", "new" }
  end
end

---Creates a bookmark
---@param name string Bookmark name
---@param revset string|nil Revision to bookmark (defaults to @)
function M.create_bookmark(name, revset)
  local cmd = { "jj", "bookmark", "create", name }
  if revset then
    table.insert(cmd, "-r")
    table.insert(cmd, revset)
  end
  util.system(cmd)
end

---Moves a bookmark
---@param name string Bookmark name
---@param revset string Target revision
function M.move_bookmark(name, revset)
  util.system { "jj", "bookmark", "move", name, "-r", revset }
end

---Deletes a bookmark
---@param name string Bookmark name
function M.delete_bookmark(name)
  util.system { "jj", "bookmark", "delete", name }
end

---Gets the workspace root
---@return string The workspace root path
function M.get_workspace_root()
  local result = exec { "jj", "root" }
  return vim.trim(result[1] or "")
end

---Checks if current directory is in a jj repository
---@return boolean True if in a jj repo
function M.is_jj_repo()
  local result = vim.fn.system { "jj", "root" }
  return vim.v.shell_error == 0
end

M.exec = exec

return M
