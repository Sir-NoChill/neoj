local a = require("plenary.async")
local jj = require("neoj.lib.jj")
local util = require("neoj.lib.util")
local logger = require("neoj.logger")

local insert = table.insert
local sha256 = vim.fn.sha256

---@class NeogitJJDiff
---@field parse fun(raw_diff: string[], raw_stats: string[]): Diff
---@field build fun(section: string, file: StatusItem)
---
---@class Diff
---@field kind string
---@field lines string[]
---@field file string
---@field info table
---@field stats table
---@field hunks Hunk
---
---@class DiffStats
---@field additions number
---@field deletions number
---
---@class Hunk
---@field file string
---@field index_from number
---@field index_len number
---@field disk_from number
---@field disk_len number
---@field diff_from number
---@field diff_to number
---@field length number
---@field hash string
---@field first number First line number in buffer
---@field last number Last line number in buffer
---@field lines string[]

local M = {}

-- TODO: Implement parse_diff_stats
-- JJ uses same unified diff format as git, so this should be identical
-- Reference: git/diff.lua:52-77
--
---@param raw string|string[]
---@return DiffStats
local function parse_diff_stats(raw)
  -- TODO: Copy implementation from git/diff.lua:52-77
  -- This parses lines like "1 file changed, 5 insertions(+), 2 deletions(-)"
  -- Should work identically for jj diff output

  error("TODO: Implement parse_diff_stats")
end

-- TODO: Implement build_diff_header
-- Reference: git/diff.lua:79-96
--
-- IMPLEMENTATION NOTES:
-- JJ produces identical unified diff headers to git:
--   diff --git a/file.lua b/file.lua
--   index abc123..def456 100644
--   --- a/file.lua
--   +++ b/file.lua
--
---@param output string[]
---@return string[], number
local function build_diff_header(output)
  -- TODO: Copy implementation from git/diff.lua:81-96
  -- Extract header lines before first @@ hunk marker

  error("TODO: Implement build_diff_header")
end

-- TODO: Implement parse_diff_info
-- Reference: git/diff.lua:98-115
--
---@param header string[]
---@param kind string
---@return string
local function parse_diff_info(header, kind)
  -- TODO: Copy implementation from git/diff.lua:98-115
  -- Extract file path from diff header

  error("TODO: Implement parse_diff_info")
end

-- TODO: Implement build_hunks
-- Reference: git/diff.lua:117-200
--
-- IMPLEMENTATION NOTES:
-- JJ uses standard unified diff format:
--   @@ -10,5 +10,6 @@ context
--   Same parsing as git
--
---@param lines string[]
---@param stats DiffStats
---@param start_idx number
---@return Hunk[]
local function build_hunks(lines, stats, start_idx)
  -- TODO: Copy implementation from git/diff.lua:117-200
  -- Parse @@ markers and build hunk structures
  -- Each hunk has: from/len, disk from/len, diff range, hash, lines

  error("TODO: Implement build_hunks")
end

-- TODO: Implement M.parse
-- Main diff parsing function
-- Reference: git/diff.lua:202-264
--
-- IMPLEMENTATION NOTES:
-- 1. Parse diff headers (same as git)
-- 2. Build hunks from @@ markers (same as git)
-- 3. Return Diff structure
--
-- JJ DIFF FORMAT (identical to git):
--   diff --git a/file.lua b/file.lua
--   index abc123..def456 100644
--   --- a/file.lua
--   +++ b/file.lua
--   @@ -1,3 +1,4 @@
--    local M = {}
--   +local new_line = true
--    return M
--
---@param raw_diff string[]
---@param raw_stats string[]
---@return Diff
function M.parse(raw_diff, raw_stats)
  -- TODO: Implement diff parsing
  -- Can largely copy from git/diff.lua:202-264
  -- Format is identical between jj and git

  error("TODO: Implement M.parse")
end

-- TODO: Implement M.build
-- Builds diff for a StatusItem
-- Reference: git/diff.lua:266-320
--
-- IMPLEMENTATION NOTES:
-- 1. For "working_copy" section:
--    - Call jj.cli.diff.revision("@").files(item.name).call()
-- 2. For "untracked" section:
--    - Show full file as additions (jj diff won't show untracked)
--    - Or call jj.cli.diff.from("none").to("@").files(item.name)
-- 3. Parse output with M.parse()
-- 4. Attach to item.diff
--
---@param section string Section name ("working_copy" or "untracked")
---@param item StatusItem Item to build diff for
function M.build(section, item)
  -- TODO: Implement diff building
  -- Key difference from git:
  -- - No --cached flag (no staging area)
  -- - Use: jj diff -r @ -- <file>
  -- - For untracked: jj diff --from root() --to @ -- <file>
  --
  -- Steps:
  -- 1. Determine revision based on section
  -- 2. Call jj.cli.diff with appropriate flags
  -- 3. Parse result with M.parse()
  -- 4. Set item.diff = parsed_diff

  error("TODO: Implement M.build")
end

return M
