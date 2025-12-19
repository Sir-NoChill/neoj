--#region TYPES

---@class HiSpec
---@field fg string
---@field bg string
---@field gui string
---@field sp string
---@field blend integer
---@field default boolean

---@class HiLinkSpec
---@field force boolean
---@field default boolean

--#endregion

local Color = require("neoj.lib.color").Color
local hl_store
local M = {}

---@param dec number
---@return string
local function to_hex(dec)
  local hex = string.format("%x", dec)
  if #hex < 6 then
    return string.rep("0", 6 - #hex) .. hex
  else
    return hex
  end
end

---@param name string Syntax group name.
---@return string|nil
local function get_fg(name)
  local color = vim.api.nvim_get_hl(0, { name = name })
  if color["link"] then
    return get_fg(color["link"])
  elseif color["reverse"] and color["bg"] then
    return "#" .. to_hex(color["bg"])
  elseif color["fg"] then
    return "#" .. to_hex(color["fg"])
  end
end

---@param name string Syntax group name.
---@return string|nil
local function get_bg(name)
  local color = vim.api.nvim_get_hl(0, { name = name })
  if color["link"] then
    return get_bg(color["link"])
  elseif color["reverse"] and color["fg"] then
    return "#" .. to_hex(color["fg"])
  elseif color["bg"] then
    return "#" .. to_hex(color["bg"])
  end
end

---@class NeojColorPalette
---@field bg0        string  Darkest background color
---@field bg1        string  Second darkest background color
---@field bg2        string  Second lightest background color
---@field bg3        string  Lightest background color
---@field grey       string  middle grey shade for foreground
---@field white      string  Foreground white (main text)
---@field red        string  Foreground red
---@field bg_red     string  Background red
---@field line_red   string  Cursor line highlight for red regions, like deleted hunks
---@field orange     string  Foreground orange
---@field bg_orange  string  background orange
---@field yellow     string  Foreground yellow
---@field bg_yellow  string  background yellow
---@field green      string  Foreground green
---@field bg_green   string  Background green
---@field line_green string  Cursor line highlight for green regions, like added hunks
---@field cyan       string  Foreground cyan
---@field bg_cyan    string  Background cyan
---@field blue       string  Foreground blue
---@field bg_blue    string  Background blue
---@field purple     string  Foreground purple
---@field bg_purple  string  Background purple
---@field md_purple  string  Background _medium_ purple. Lighter than bg_purple.
---@field italic     boolean enable italics?
---@field bold       boolean enable bold?
---@field underline  boolean enable underline?

-- stylua: ignore start
---@param config NeojConfig
---@return NeojColorPalette
local function make_palette(config)
  local bg        = Color.from_hex(get_bg("Normal") or (vim.o.bg == "dark" and "#22252A" or "#eeeeee"))
  local fg        = Color.from_hex((vim.o.bg == "dark" and "#fcfcfc" or "#22252A"))
  local red       = Color.from_hex(config.highlight.red    or get_fg("Error")       or "#E06C75")
  local orange    = Color.from_hex(config.highlight.orange or get_fg("SpecialChar") or "#ffcb6b")
  local yellow    = Color.from_hex(config.highlight.yellow or get_fg("PreProc")     or "#FFE082")
  local green     = Color.from_hex(config.highlight.green  or get_fg("String")      or "#C3E88D")
  local cyan      = Color.from_hex(config.highlight.cyan   or get_fg("Operator")    or "#89ddff")
  local blue      = Color.from_hex(config.highlight.blue   or get_fg("Macro")       or "#82AAFF")
  local purple    = Color.from_hex(config.highlight.purple or get_fg("Include")     or "#C792EA")

  local bg_factor = vim.o.bg == "dark" and 1 or -1

  local default   = {
    bg0        = bg:to_css(),
    bg1        = bg:shade(bg_factor * 0.019):to_css(),
    bg2        = bg:shade(bg_factor * 0.065):to_css(),
    bg3        = bg:shade(bg_factor * 0.11):to_css(),
    grey       = bg:shade(bg_factor * 0.4):to_css(),
    white      = fg:to_css(),
    red        = red:to_css(),
    bg_red     = red:shade(bg_factor * -0.18):to_css(),
    line_red   = get_bg("DiffDelete") or red:shade(bg_factor * -0.6):set_saturation(0.4):to_css(),
    orange     = orange:to_css(),
    bg_orange  = orange:shade(bg_factor * -0.17):to_css(),
    yellow     = yellow:to_css(),
    bg_yellow  = yellow:shade(bg_factor * -0.17):to_css(),
    green      = green:to_css(),
    bg_green   = green:shade(bg_factor * -0.18):to_css(),
    line_green = get_bg("DiffAdd") or green:shade(bg_factor * -0.72):set_saturation(0.2):to_css(),
    cyan       = cyan:to_css(),
    bg_cyan    = cyan:shade(bg_factor * -0.18):to_css(),
    blue       = blue:to_css(),
    bg_blue    = blue:shade(bg_factor * -0.18):to_css(),
    purple     = purple:to_css(),
    bg_purple  = purple:shade(bg_factor * -0.18):to_css(),
    md_purple  = purple:shade(0.18):to_css(),
    italic     = true,
    bold       = true,
    underline  = true,
  }

  return vim.tbl_extend("keep", config.highlight or {}, default)
end
-- stylua: ignore end

-- https://github.com/lewis6991/gitsigns.nvim/blob/1e01b2958aebb79f1c33e7427a1bac131a678e0d/lua/gitsigns/highlight.lua#L250
--- @param hl_name string
--- @return boolean
local function is_set(hl_name)
  local exists, hl = pcall(vim.api.nvim_get_hl, 0, { name = hl_name })
  if not exists then
    return false
  end

  return not vim.tbl_isempty(hl)
end

---@param config NeojConfig
function M.setup(config)
  local palette = make_palette(config)

  -- stylua: ignore
  hl_store = {
    NeojGraphAuthor              = { fg = palette.orange },
    NeojGraphRed                 = { fg = palette.red },
    NeojGraphWhite               = { fg = palette.white },
    NeojGraphYellow              = { fg = palette.yellow },
    NeojGraphGreen               = { fg = palette.green },
    NeojGraphCyan                = { fg = palette.cyan },
    NeojGraphBlue                = { fg = palette.blue },
    NeojGraphPurple              = { fg = palette.purple },
    NeojGraphGray                = { fg = palette.grey },
    NeojGraphOrange              = { fg = palette.orange },
    NeojGraphBoldOrange          = { fg = palette.orange, bold = palette.bold },
    NeojGraphBoldRed             = { fg = palette.red, bold = palette.bold },
    NeojGraphBoldWhite           = { fg = palette.white, bold = palette.bold },
    NeojGraphBoldYellow          = { fg = palette.yellow, bold = palette.bold },
    NeojGraphBoldGreen           = { fg = palette.green, bold = palette.bold },
    NeojGraphBoldCyan            = { fg = palette.cyan, bold = palette.bold },
    NeojGraphBoldBlue            = { fg = palette.blue, bold = palette.bold },
    NeojGraphBoldPurple          = { fg = palette.purple, bold = palette.bold },
    NeojGraphBoldGray            = { fg = palette.grey, bold = palette.bold },
    NeojSubtleText               = { link = "Comment" },
    NeojSignatureGood            = { link = "NeojGraphGreen" },
    NeojSignatureBad             = { link = "NeojGraphBoldRed" },
    NeojSignatureMissing         = { link = "NeojGraphPurple" },
    NeojSignatureNone            = { link = "NeojSubtleText" },
    NeojSignatureGoodUnknown     = { link = "NeojGraphBlue" },
    NeojSignatureGoodExpired     = { link = "NeojGraphOrange" },
    NeojSignatureGoodExpiredKey  = { link = "NeojGraphYellow" },
    NeojSignatureGoodRevokedKey  = { link = "NeojGraphRed" },
    NeojNormal                   = { link = "Normal" },
    NeojNormalFloat              = { link = "NeojNormal" },
    NeojFloatBorder              = { link = "NeojNormalFloat" },
    NeojSignColumn               = { fg = "None", bg = "None" },
    NeojCursorLine               = { link = "CursorLine" },
    NeojCursorLineNr             = { link = "CursorLineNr" },
    NeojHunkMergeHeader          = { fg = palette.bg2, bg = palette.grey, bold = palette.bold },
    NeojHunkMergeHeaderHighlight = { fg = palette.bg0, bg = palette.bg_cyan, bold = palette.bold },
    NeojHunkMergeHeaderCursor    = { fg = palette.bg0, bg = palette.bg_cyan, bold = palette.bold },
    NeojHunkHeader               = { fg = palette.bg0, bg = palette.grey, bold = palette.bold },
    NeojHunkHeaderHighlight      = { fg = palette.bg0, bg = palette.md_purple, bold = palette.bold },
    NeojHunkHeaderCursor         = { fg = palette.bg0, bg = palette.md_purple, bold = palette.bold },
    NeojDiffContext              = { bg = palette.bg1 },
    NeojDiffContextHighlight     = { bg = palette.bg2 },
    NeojDiffContextCursor        = { bg = palette.bg1 },
    NeojDiffAdditions            = { fg = palette.bg_green },
    NeojDiffAdd                  = { bg = palette.line_green, fg = palette.bg_green },
    NeojDiffAddHighlight         = { bg = palette.line_green, fg = palette.green },
    NeojDiffAddCursor            = { bg = palette.bg1, fg = palette.green },
    NeojDiffDeletions            = { fg = palette.bg_red },
    NeojDiffDelete               = { bg = palette.line_red, fg = palette.bg_red },
    NeojDiffDeleteHighlight      = { bg = palette.line_red, fg = palette.red },
    NeojDiffDeleteCursor         = { bg = palette.bg1, fg = palette.red },
    NeojPopupSectionTitle        = { link = "Function" },
    NeojPopupBranchName          = { link = "String" },
    NeojPopupBold                = { bold = palette.bold },
    NeojPopupSwitchKey           = { fg = palette.purple },
    NeojPopupSwitchEnabled       = { link = "SpecialChar" },
    NeojPopupSwitchDisabled      = { link = "NeojSubtleText" },
    NeojPopupOptionKey           = { fg = palette.purple },
    NeojPopupOptionEnabled       = { link = "SpecialChar" },
    NeojPopupOptionDisabled      = { link = "NeojSubtleText" },
    NeojPopupConfigKey           = { fg = palette.purple },
    NeojPopupConfigEnabled       = { link = "SpecialChar" },
    NeojPopupConfigDisabled      = { link = "NeojSubtleText" },
    NeojPopupActionKey           = { fg = palette.purple },
    NeojPopupActionDisabled      = { link = "NeojSubtleText" },
    NeojFilePath                 = { fg = palette.blue, italic = palette.italic },
    NeojCommitViewHeader         = { bg = palette.bg_cyan, fg = palette.bg0 },
    NeojCommitViewDescription    = { link = "String" },
    NeojDiffHeader               = { bg = palette.bg3, fg = palette.blue, bold = palette.bold },
    NeojDiffHeaderHighlight      = { bg = palette.bg3, fg = palette.orange, bold = palette.bold },
    NeojCommandText              = { link = "NeojSubtleText" },
    NeojCommandTime              = { link = "NeojSubtleText" },
    NeojCommandCodeNormal        = { link = "String" },
    NeojCommandCodeError         = { link = "Error" },
    NeojBranch                   = { fg = palette.blue, bold = palette.bold },
    NeojBranchHead               = { fg = palette.blue, bold = palette.bold, underline = palette.underline },
    NeojRemote                   = { fg = palette.green, bold = palette.bold },
    NeojUnmergedInto             = { fg = palette.bg_purple, bold = palette.bold },
    NeojUnpushedTo               = { fg = palette.bg_purple, bold = palette.bold },
    NeojUnpulledFrom             = { fg = palette.bg_purple, bold = palette.bold },
    NeojStatusHEAD               = {},
    NeojObjectId                 = { link = "NeojSubtleText" },
    NeojStash                    = { link = "NeojSubtleText" },
    NeojRebaseDone               = { link = "NeojSubtleText" },
    NeojFold                     = { fg = "None", bg = "None" },
    NeojFoldColumn               = { fg = "None", bg = "None" },
    NeojWinSeparator             = { link = "WinSeparator" },
    NeojChangeMuntracked         = { link = "NeojChangeModified" },
    NeojChangeAuntracked         = { link = "NeojChangeAdded" },
    NeojChangeNuntracked         = { link = "NeojChangeNewFile" },
    NeojChangeDuntracked         = { link = "NeojChangeDeleted" },
    NeojChangeCuntracked         = { link = "NeojChangeCopied" },
    NeojChangeUuntracked         = { link = "NeojChangeUpdated" },
    NeojChangeRuntracked         = { link = "NeojChangeRenamed" },
    NeojChangeDDuntracked        = { link = "NeojChangeUnmerged" },
    NeojChangeUUuntracked        = { link = "NeojChangeUnmerged" },
    NeojChangeAAuntracked        = { link = "NeojChangeUnmerged" },
    NeojChangeDUuntracked        = { link = "NeojChangeUnmerged" },
    NeojChangeUDuntracked        = { link = "NeojChangeUnmerged" },
    NeojChangeAUuntracked        = { link = "NeojChangeUnmerged" },
    NeojChangeUAuntracked        = { link = "NeojChangeUnmerged" },
    NeojChangeUntrackeduntracked = { fg = "None" },
    NeojChangeMunstaged          = { link = "NeojChangeModified" },
    NeojChangeAunstaged          = { link = "NeojChangeAdded" },
    NeojChangeNunstaged          = { link = "NeojChangeNewFile" },
    NeojChangeDunstaged          = { link = "NeojChangeDeleted" },
    NeojChangeCunstaged          = { link = "NeojChangeCopied" },
    NeojChangeUunstaged          = { link = "NeojChangeUpdated" },
    NeojChangeRunstaged          = { link = "NeojChangeRenamed" },
    NeojChangeTunstaged          = { link = "NeojChangeUpdated" },
    NeojChangeDDunstaged         = { link = "NeojChangeUnmerged" },
    NeojChangeUUunstaged         = { link = "NeojChangeUnmerged" },
    NeojChangeAAunstaged         = { link = "NeojChangeUnmerged" },
    NeojChangeDUunstaged         = { link = "NeojChangeUnmerged" },
    NeojChangeUDunstaged         = { link = "NeojChangeUnmerged" },
    NeojChangeAUunstaged         = { link = "NeojChangeUnmerged" },
    NeojChangeUAunstaged         = { link = "NeojChangeUnmerged" },
    NeojChangeUntrackedunstaged  = { fg = "None" },
    NeojChangeMstaged            = { link = "NeojChangeModified" },
    NeojChangeAstaged            = { link = "NeojChangeAdded" },
    NeojChangeNstaged            = { link = "NeojChangeNewFile" },
    NeojChangeDstaged            = { link = "NeojChangeDeleted" },
    NeojChangeCstaged            = { link = "NeojChangeCopied" },
    NeojChangeUstaged            = { link = "NeojChangeUpdated" },
    NeojChangeRstaged            = { link = "NeojChangeRenamed" },
    NeojChangeTstaged            = { link = "NeojChangeUpdated" },
    NeojChangeDDstaged           = { link = "NeojChangeUnmerged" },
    NeojChangeUUstaged           = { link = "NeojChangeUnmerged" },
    NeojChangeAAstaged           = { link = "NeojChangeUnmerged" },
    NeojChangeDUstaged           = { link = "NeojChangeUnmerged" },
    NeojChangeUDstaged           = { link = "NeojChangeUnmerged" },
    NeojChangeAUstaged           = { link = "NeojChangeUnmerged" },
    NeojChangeUAstaged           = { link = "NeojChangeUnmerged" },
    NeojChangeUntrackedstaged    = { fg = "None" },
    NeojChangeModified           = { fg = palette.bg_blue, bold = palette.bold, italic = palette.italic },
    NeojChangeAdded              = { fg = palette.bg_green, bold = palette.bold, italic = palette.italic },
    NeojChangeDeleted            = { fg = palette.bg_red, bold = palette.bold, italic = palette.italic },
    NeojChangeRenamed            = { fg = palette.bg_purple, bold = palette.bold, italic = palette.italic },
    NeojChangeUpdated            = { fg = palette.bg_orange, bold = palette.bold, italic = palette.italic },
    NeojChangeCopied             = { fg = palette.bg_cyan, bold = palette.bold, italic = palette.italic },
    NeojChangeUnmerged           = { fg = palette.bg_yellow, bold = palette.bold, italic = palette.italic },
    NeojChangeNewFile            = { fg = palette.bg_green, bold = palette.bold, italic = palette.italic },
    NeojSectionHeader            = { fg = palette.bg_purple, bold = palette.bold },
    NeojSectionHeaderCount       = {},
    NeojUntrackedfiles           = { link = "NeojSectionHeader" },
    NeojUnstagedchanges          = { link = "NeojSectionHeader" },
    NeojUnmergedchanges          = { link = "NeojSectionHeader" },
    NeojUnpulledchanges          = { link = "NeojSectionHeader" },
    NeojUnpushedchanges          = { link = "NeojSectionHeader" },
    NeojRecentcommits            = { link = "NeojSectionHeader" },
    NeojStagedchanges            = { link = "NeojSectionHeader" },
    NeojStashes                  = { link = "NeojSectionHeader" },
    NeojMerging                  = { link = "NeojSectionHeader" },
    NeojBisecting                = { link = "NeojSectionHeader" },
    NeojRebasing                 = { link = "NeojSectionHeader" },
    NeojPicking                  = { link = "NeojSectionHeader" },
    NeojReverting                = { link = "NeojSectionHeader" },
    NeojTagName                  = { fg = palette.yellow },
    NeojTagDistance              = { fg = palette.cyan },
    NeojFloatHeader              = { bg = palette.bg0, bold = palette.bold },
    NeojFloatHeaderHighlight     = { bg = palette.bg2, fg = palette.cyan, bold = palette.bold },
    NeojActiveItem               = { bg = palette.bg_orange, fg = palette.bg0, bold = palette.bold },
  }

  for group, hl in pairs(hl_store) do
    if not is_set(group) then
      hl.default = true
      vim.api.nvim_set_hl(0, group, hl)
    end
  end
end

return M
