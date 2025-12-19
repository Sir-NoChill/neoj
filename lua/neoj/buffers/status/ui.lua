local Ui = require("neoj.lib.ui")
local Component = require("neoj.lib.ui.component")
local util = require("neoj.lib.util")
local common = require("neoj.buffers.common")
local config = require("neoj.config")
local a = require("plenary.async")
local state = require("neoj.lib.state")

local col = Ui.col
local row = Ui.row
local text = Ui.text

local map = util.map

local EmptyLine = common.EmptyLine
local List = common.List
local DiffHunks = common.DiffHunks

local M = {}

-- Hint bar for JJ (no stage/unstage)
local HINT = Component.new(function(props)
  ---@return table<string, string[]>
  local function reversed_lookup(tbl)
    local result = {}
    for k, v in pairs(tbl) do
      if v then
        local current = result[v]
        if current then
          table.insert(current, k)
        else
          result[v] = { k }
        end
      end
    end

    return result
  end

  local reversed_status_map = reversed_lookup(props.config.mappings.status)
  local reversed_popup_map = reversed_lookup(props.config.mappings.popup)

  local entry = function(name, hint)
    local keys = reversed_status_map[name] or reversed_popup_map[name]
    local key_hint

    if keys and #keys > 0 then
      key_hint = table.concat(keys, " ")
    else
      key_hint = "<unmapped>"
    end

    return row {
      text.highlight("NeojPopupActionKey")(key_hint),
      text(" "),
      text(hint),
    }
  end

  return row {
    text.highlight("NeojSubtleText")("Hint: "),
    entry("Toggle", "toggle"),
    text.highlight("NeojSubtleText")(" | "),
    entry("Discard", "discard"),
    text.highlight("NeojSubtleText")(" | "),
    entry("CommitPopup", "describe"),
    text.highlight("NeojSubtleText")(" | "),
    entry("HelpPopup", "help"),
  }
end)

-- Current change header (@ in jj)
local CurrentChange = Component.new(function(props)
  local change_id_short = props.current.change_id and props.current.change_id:sub(1, 8) or "zzzzzzzz"
  local commit_id_short = props.current.commit_id and props.current.commit_id:sub(1, 8) or "00000000"

  local status_components = {}
  if props.current.has_conflicts then
    table.insert(status_components, text(" "))
    table.insert(status_components, text.highlight("NeojUntrackedfiles")("(has conflicts)"))
  elseif props.current.is_empty then
    table.insert(status_components, text(" "))
    table.insert(status_components, text.highlight("NeojSubtleText")("(empty)"))
  end

  return row(
    util.merge({
      text.highlight("NeojStatusHEAD")(util.pad_right("Current: ", props.HEAD_padding)),
      text.highlight("NeojObjectId")(commit_id_short),
      text(" "),
      text.highlight("NeojBranch")(change_id_short),
      text(" "),
      text(props.current.description or "(no description)"),
    }, status_components),
    { yankable = props.current.change_id }
  )
end)

local SectionTitle = Component.new(function(props)
  return { text.highlight(props.highlight or "NeojSectionHeader")(props.title) }
end)

local Section = Component.new(function(props)
  local count
  if props.count then
    count = { text(" ("), text.highlight("NeojSectionHeaderCount")(#props.items), text(")") }
  end

  return col.tag("Section")({
    row(util.merge(props.title, count or {})),
    col(map(props.items, props.render)),
    EmptyLine(),
  }, {
    foldable = true,
    folded = props.folded,
    section = props.name,
    id = props.name,
  })
end)

local SectionItemFile = function(section, config)
  return Component.new(function(item)
    local load_diff = function(item)
      ---@param this Component
      ---@param ui Ui
      ---@param prefix string|nil
      return a.void(function(this, ui, prefix)
        this.options.on_open = nil
        this.options.folded = false

        local row, _ = this:row_range_abs()
        row = row + 1 -- Filename row

        local diff = item.diff
        if diff then
          for _, hunk in ipairs(diff.hunks) do
            hunk.first = row
            hunk.last = row + hunk.length
            row = hunk.last + 1

            if prefix then
              local key = ("%s--%s"):format(prefix, hunk.hash)
              if ui._node_fold_state and ui._node_fold_state[key] then
                hunk._folded = ui._node_fold_state[key].folded
              end
            end
          end

          ui.buf:with_locked_viewport(function()
            this:append(DiffHunks(diff))
            ui:update()
          end)
        end
      end)
    end

    local mode = config.status.mode_text[item.mode]
    local mode_text
    if mode == "" then
      mode_text = ""
    elseif config.status.mode_padding > 0 then
      mode_text = util.pad_right(
        mode,
        util.max_length(vim.tbl_values(config.status.mode_text)) + config.status.mode_padding
      )
    end

    local name = item.original_name and ("%s -> %s"):format(item.original_name, item.name) or item.name
    local highlight = ("NeojChange%s%s"):format(item.mode:gsub("%?", "Untracked"), section)

    return col.tag("Item")({
      row {
        text.highlight(highlight)(mode_text),
        text(name),
      },
    }, {
      foldable = true,
      folded = true,
      on_open = load_diff(item),
      context = true,
      id = ("%s--%s"):format(section, item.name),
      yankable = item.name,
      filename = item.name,
      item = item,
    })
  end)
end

local SectionItemRecent = Component.new(function(item)
  local change_id_short = item.change_id and item.change_id:sub(1, 8) or "????????"
  local commit_id_short = item.commit_id and item.commit_id:sub(1, 7) or "-------"

  local bookmark_components = {}
  if item.bookmarks and #item.bookmarks > 0 then
    table.insert(bookmark_components, text(" "))
    table.insert(bookmark_components, text.highlight("NeojSubtleText")("("))
    for i, bookmark in ipairs(item.bookmarks) do
      if i > 1 then
        table.insert(bookmark_components, text.highlight("NeojSubtleText")(", "))
      end
      table.insert(bookmark_components, text.highlight("NeojBranch")(bookmark))
    end
    table.insert(bookmark_components, text.highlight("NeojSubtleText")(")"))
  end

  local current_indicator = item.is_current and "@ " or "  "

  return row(
    util.merge({
      text(current_indicator),
      text.highlight("NeojObjectId")(change_id_short),
      text(" "),
      text.highlight("NeojSubtleText")(commit_id_short),
      text(" "),
      text(item.description or "(no description)"),
    }, bookmark_components),
    { yankable = item.change_id }
  )
end)

local SectionItemBookmark = Component.new(function(item)
  local change_id_short = item.change_id and item.change_id:sub(1, 8) or "????????"

  local indicator = item.is_current and "* " or "  "
  local name_highlight = item.is_remote and "NeojRemote" or "NeojBranch"

  local tracking_components = {}
  if item.tracking then
    table.insert(tracking_components, text(" "))
    table.insert(tracking_components, text.highlight("NeojSubtleText")("->"))
    table.insert(tracking_components, text(" "))
    table.insert(tracking_components, text.highlight("NeojRemote")(item.tracking))
  end

  return row(
    util.merge({
      text(indicator),
      text.highlight(name_highlight)(item.name),
      text(" "),
      text.highlight("NeojObjectId")(change_id_short),
    }, tracking_components),
    { yankable = item.change_id }
  )
end)

function M.Status(state, config)
  local show_hint = not config.disable_hint

  local show_working_copy = state.working_copy
    and state.working_copy.items
    and #state.working_copy.items > 0

  local show_untracked = state.untracked
    and state.untracked.items
    and #state.untracked.items > 0

  local show_recent = state.recent
    and state.recent.items
    and #state.recent.items > 0

  local show_bookmarks = state.bookmarks
    and state.bookmarks.items
    and #state.bookmarks.items > 0

  return {
    List {
      items = {
        show_hint and HINT { config = config },
        show_hint and EmptyLine(),
        col.tag("Section")({
          CurrentChange {
            current = state.current,
            HEAD_padding = config.status.HEAD_padding,
          },
        }, { foldable = true, folded = config.status.HEAD_folded }),
        EmptyLine(),
        show_bookmarks and Section {
          title = SectionTitle { title = "Bookmarks", highlight = "NeojBranch" },
          count = false,
          render = SectionItemBookmark,
          items = state.bookmarks.items,
          folded = false,
          name = "bookmarks",
        },
        show_working_copy and Section {
          title = SectionTitle { title = "Working copy changes", highlight = "NeojUnstagedchanges" },
          count = true,
          render = SectionItemFile("working_copy", config),
          items = state.working_copy.items,
          folded = config.sections.unstaged and config.sections.unstaged.folded or false,
          name = "working_copy",
        },
        show_untracked and Section {
          title = SectionTitle { title = "Untracked files", highlight = "NeojUntrackedfiles" },
          count = true,
          render = SectionItemFile("untracked", config),
          items = state.untracked.items,
          folded = config.sections.untracked and config.sections.untracked.folded or false,
          name = "untracked",
        },
        show_recent and Section {
          title = SectionTitle { title = "Recent changes", highlight = "NeojRecentcommits" },
          count = false,
          render = SectionItemRecent,
          items = state.recent.items,
          folded = config.sections.recent and config.sections.recent.folded or false,
          name = "recent",
        },
      },
    },
  }
end

return M
