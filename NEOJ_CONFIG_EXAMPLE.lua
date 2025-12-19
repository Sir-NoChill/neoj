-- Neoj Configuration Example
-- Place this in your Neovim config (e.g., ~/.config/nvim/lua/config/neoj.lua)
-- Then require it in your init.lua: require("config.neoj")

require("neoj").setup({
  -- Core Settings
  -- Path to jj executable (detected: /usr/bin/jj on this system)
  jj_executable = "/usr/bin/jj",

  -- Git executable (still used for some git-interop operations)
  git_executable = "/usr/bin/git",

  -- JJ Templates for parsing command output
  -- These templates use jj's template language with null separators for reliable parsing
  jj_templates = {
    -- Log template: parses change_id, commit_id, description, and bookmarks
    log = [[change_id.short() ++ "\0" ++ commit_id.short() ++ "\0" ++ if(description, description.first_line(), "(no description)") ++ "\0" ++ bookmarks.join(" ") ++ "\0" ++ "\n"]],

    -- Current change template: for getting @ (working copy) info
    current = [[change_id.short() ++ "\0" ++ commit_id.short() ++ "\0" ++ description]],
  },

  -- UI Settings
  disable_hint = false,
  disable_context_highlighting = false,
  disable_signs = false,
  graph_style = "ascii",  -- "ascii", "unicode", or custom

  -- Process Settings
  process_spinner = true,  -- Show spinner for long-running commands

  -- Signs Configuration
  signs = {
    hunk = { "", "" },
    item = { ">", "v" },
    section = { ">", "v" },
  },

  -- Highlighting
  disable_insert_on_commit = "auto",  -- "auto", true, or false

  -- Filewatcher
  filewatcher = {
    enabled = true,
  },

  -- Keymaps (default mappings)
  use_default_keymaps = true,

  -- Custom mappings example (uncomment to use)
  -- mappings = {
  --   status = {
  --     ["<space>"] = "Toggle",
  --     ["d"] = "DiffAtFile",
  --     ["$"] = "CommandHistory",
  --     ["q"] = "Close",
  --     ["<cr>"] = "GoToFile",
  --   },
  -- },

  -- Integration Settings
  integrations = {
    telescope = true,
    diffview = true,
    fzf_lua = false,
  },

  -- Remember settings across sessions
  remember_settings = true,
  use_per_project_settings = true,

  -- Console Colors (optional)
  console_timeout = 2000,
  auto_show_console = true,

  -- Commit Editor Settings
  commit_editor = {
    kind = "tab",  -- "tab", "replace", "split", "vsplit", "floating"
  },

  -- Status Buffer Settings
  status = {
    recent_commit_count = 10,
  },

  -- Log View Settings
  log_view = {
    kind = "tab",
  },

  -- Diff View Settings
  commit_view = {
    kind = "tab",
  },
})

-- Optional: Set up autocmds for Neoj events
-- These events fire when Neoj operations complete
local group = vim.api.nvim_create_augroup("NeojUserEvents", { clear = true })

-- Example: Notification when commit completes
vim.api.nvim_create_autocmd("User", {
  pattern = "NeojCommitComplete",
  group = group,
  callback = function()
    vim.notify("Neoj: Commit complete!", vim.log.levels.INFO)
  end,
})

-- Example: Auto-pull after fetch
vim.api.nvim_create_autocmd("User", {
  pattern = "NeojFetchComplete",
  group = group,
  callback = function()
    vim.notify("Neoj: Fetch complete!", vim.log.levels.INFO)
  end,
})

-- Example: Refresh status after push
vim.api.nvim_create_autocmd("User", {
  pattern = "NeojPushComplete",
  group = group,
  callback = function()
    vim.notify("Neoj: Push complete!", vim.log.levels.INFO)
    require("neoj").refresh()
  end,
})
