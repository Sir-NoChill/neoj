local Ui = require("neoj.lib.ui")
local util = require("neoj.lib.util")

local text = Ui.text
local col = Ui.col
local row = Ui.row
local map = util.map

local M = {}

local function ReflogEntry(entry)
  local change_id_short = entry.change_id and entry.change_id:sub(1, 8) or "????????"
  local commit_id_short = entry.commit_id and entry.commit_id:sub(1, 7) or "-------"

  return row({
    text.highlight("NeojObjectId")(change_id_short),
    text(" "),
    text.highlight("NeojSubtleText")(commit_id_short),
    text(" "),
    text(entry.message or "(no description)"),
  }, { yankable = entry.change_id })
end

function M.ReflogView(entries)
  if not entries or #entries == 0 then
    return {
      col {
        row { text("") },
        row { text.highlight("NeojSubtleText")("No history") },
      },
    }
  end

  return {
    col {
      row { text("") },
      row { text.highlight("NeojSectionHeader")("Change History") },
    },
    col(map(entries, ReflogEntry)),
  }
end

return M
