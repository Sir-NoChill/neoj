local M = {}

local Ui = require("neoj.lib.ui")
local util = require("neoj.lib.util")
local common_ui = require("neoj.buffers.common")

local Diff = common_ui.Diff
local text = Ui.text
local col = Ui.col
local row = Ui.row
local map = util.map

function M.OverviewFile(file)
  return row.tag("OverviewFile") {
    text.highlight("NeojFilePath")(file.path),
    text("  | "),
    text.highlight("Number")(util.pad_left(file.changes, 5)),
    text("  "),
    text.highlight("NeojDiffAdditions")(file.insertions),
    text.highlight("NeojDiffDeletions")(file.deletions),
  }
end

local function commit_header_arg(info)
  if info.oid ~= info.commit_arg then
    return row { text(info.commit_arg .. " "), text.highlight("NeojObjectId")(info.oid) }
  else
    return row {}
  end
end

function M.CommitHeader(info)
  local header = {
    row {
      text.highlight("NeojSubtleText")("Commit ID: "),
      text.highlight("NeojObjectId")(info.oid or ""),
    },
  }

  if info.change_id and info.change_id ~= "" then
    table.insert(header, row {
      text.highlight("NeojSubtleText")("Change ID: "),
      text.highlight("NeojBranch")(info.change_id),
    })
  end

  table.insert(header, row {
    text.highlight("NeojSubtleText")("Author:    "),
    text((info.author_name or "") .. " <" .. (info.author_email or "") .. ">"),
  })
  table.insert(header, row {
    text.highlight("NeojSubtleText")("Date:      "),
    text(info.author_date or ""),
  })

  return col(header)
end

function M.SignatureBlock(signature_block)
  if vim.tbl_isempty(signature_block or {}) then
    return text("")
  end

  return col(util.merge(map(signature_block, text), { text("") }), { tag = "Signature" })
end

function M.CommitView(info, overview, signature_block, item_filter)
  if item_filter then
    overview.files = util.filter_map(overview.files, function(file)
      if vim.tbl_contains(item_filter, vim.trim(file.path)) then
        return file
      end
    end)

    info.diffs = util.filter_map(info.diffs, function(diff)
      if vim.tbl_contains(item_filter, vim.trim(diff.file)) then
        return diff
      end
    end)
  end

  return {
    M.CommitHeader(info),
    text(""),
    col(map(info.description, text), { highlight = "NeojCommitViewDescription", tag = "Description" }),
    text(""),
    M.SignatureBlock(signature_block),
    text(overview.summary),
    col(map(overview.files, M.OverviewFile), { tag = "OverviewFileList" }),
    text(""),
    col(map(info.diffs, Diff), { tag = "DiffList" }),
  }
end

return M
