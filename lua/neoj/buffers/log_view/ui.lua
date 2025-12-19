local util = require("neoj.lib.util")

local Ui = require("neoj.lib.ui")
local text = Ui.text
local col = Ui.col
local row = Ui.row

local M = {}

local function LogEntry(commit)
  local change_id_short = commit.change_id and commit.change_id:sub(1, 8) or "????????"
  local commit_id_short = commit.commit_id and commit.commit_id:sub(1, 7) or "-------"

  local bookmark_components = {}
  if commit.bookmarks and #commit.bookmarks > 0 then
    table.insert(bookmark_components, text(" "))
    table.insert(bookmark_components, text.highlight("NeojSubtleText")("("))
    for i, bookmark in ipairs(commit.bookmarks) do
      if i > 1 then
        table.insert(bookmark_components, text.highlight("NeojSubtleText")(", "))
      end
      table.insert(bookmark_components, text.highlight("NeojBranch")(bookmark))
    end
    table.insert(bookmark_components, text.highlight("NeojSubtleText")(")"))
  end

  return row(
    util.merge({
      text.highlight("NeojObjectId")(change_id_short),
      text(" "),
      text.highlight("NeojSubtleText")(commit_id_short),
      text(" "),
      text(commit.message or commit.subject or "(no description)"),
    }, bookmark_components),
    { yankable = commit.change_id, oid = commit.commit_id }
  )
end

---@param commits CommitLogEntry[]
---@return table
function M.View(commits)
  local entries = {}

  table.insert(entries, col { row { text("") } })

  for _, commit in ipairs(commits) do
    if commit.change_id then
      table.insert(entries, LogEntry(commit))
    end
  end

  table.insert(
    entries,
    col {
      row { text("") },
      row {
        text.highlight("NeojGraphBoldBlue")("Type"),
        text.highlight("NeojGraphBoldCyan")(" + "),
        text.highlight("NeojGraphBoldBlue")("to show more history"),
      },
    }
  )

  return entries
end

return M
