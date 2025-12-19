--[[
Persistent User Settings Management

This module handles persistent user preferences across Neoj sessions,
such as section fold states, window positions, etc.

IMPORTANT: This is NOT for repository state!
- Repository state: lua/neoj/lib/jj/repository.lua (NeojRepoState)
- User settings: This file (NeojState)

Settings are stored in:
  ~/.local/state/nvim/neoj/state (or per-project if configured)
]]

local logger = require("neoj.logger")
local config = require("neoj.config")
local Path = require("plenary.path")

---@class NeojState Persistent user settings (NOT repository state)
---@field loaded boolean Whether state module has been initialized
---@field _enabled boolean Whether persistent settings are enabled
---@field state table Key-value store of user preferences
---@field path Path File path where settings are stored
local M = {}

M.loaded = false

local function log(message)
  logger.debug(string.format("[STATE]: %s: '%s'", message, M.path:absolute()))
end

---@return Path
function M.filepath(config)
  local state_path = Path:new(vim.fn.stdpath("state")):joinpath("neoj")
  local filename = "state"

  if config.use_per_project_settings then
    filename = vim.uv.cwd():gsub("^(%a):", "/%1"):gsub("/", "%%"):gsub(Path.path.sep, "%%")
  end

  return state_path:joinpath(filename)
end

---Initializes persistent user settings
---@param config NeojConfig Configuration object
function M.setup(config)
  if M.loaded then
    return
  end

  M.path = M.filepath(config)
  M._enabled = config.remember_settings
  M.state = M.read()
  M.loaded = true
  log("Loaded")
end

---@return boolean
function M.enabled()
  return M.loaded and M._enabled
end

---Reads state from disk
---@return table
function M.read()
  if not M.enabled then
    return {}
  end

  if not M.path:exists() then
    log("Creating file")
    M.path:touch { parents = true }
    M.path:write(vim.mpack.encode {}, "w")
  end

  log("Reading file")
  local content = M.path:read()
  if content then
    return vim.mpack.decode(content)
  else
    return {}
  end
end

---Writes state to disk
function M.write()
  if not M.enabled() then
    return
  end

  log("Writing file")
  M.path:write(vim.mpack.encode(M.state), "w")
end

---Construct a cache-key from a table
---@param key_table table
---@return string
local function gen_key(key_table)
  return table.concat(key_table, "--")
end

---Set option and write to disk
---@param key string[]
---@param value any
function M.set(key, value)
  if not M.enabled() then
    return
  end

  local cache_key = gen_key(key)
  if not vim.tbl_contains(config.values.ignored_settings, cache_key) then
    if value == "" then
      M.state[cache_key] = nil
    else
      M.state[cache_key] = value
    end

    M.write()
  end
end

---Get option. If value isn't set, return provided default.
---@param key table
---@param default any
---@return any
function M.get(key, default)
  if not M.enabled() then
    return default
  end

  local value = M.state[gen_key(key)]
  if value ~= nil then
    return value
  else
    return default
  end
end

---Reset current state, removing whats written to disk
function M._reset()
  log("Reset file")
  M.path:write(vim.mpack.encode {}, "w")
  M.state = {}
end

return M
