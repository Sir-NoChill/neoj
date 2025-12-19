local M = {}

local Ui = require("neoj.lib.ui")
local util = require("neoj.lib.util")

local text = Ui.text
local col = Ui.col
local row = Ui.row
local map = util.map

local function BookmarkEntry(bookmark)
  local change_id_short = bookmark.change_id and bookmark.change_id:sub(1, 8) or "????????"
  local indicator = bookmark.is_current and "* " or "  "
  local name_hl = bookmark.is_remote and "NeojRemote" or "NeojBranch"

  local tracking = {}
  if bookmark.tracking then
    table.insert(tracking, text(" -> "))
    table.insert(tracking, text.highlight("NeojRemote")(bookmark.tracking))
  end

  return row(
    util.merge({
      text(indicator),
      text.highlight(name_hl)(bookmark.name),
      text(" "),
      text.highlight("NeojObjectId")(change_id_short),
      text(" "),
      text(bookmark.description or ""),
    }, tracking),
    { yankable = bookmark.change_id }
  )
end

function M.RefsView(bookmarks)
  if not bookmarks or #bookmarks == 0 then
    return {
      col {
        row { text("") },
        row { text.highlight("NeojSubtleText")("No bookmarks") },
      },
    }
  end

  return {
    col {
      row { text("") },
      row { text.highlight("NeojSectionHeader")("Bookmarks") },
    },
    col(map(bookmarks, BookmarkEntry)),
  }
end

return M
