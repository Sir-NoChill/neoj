local jj = require("neoj.lib.jj")
local process = require("neoj.process")
local util = require("neoj.lib.util")
local Path = require("plenary.path")
local runner = require("neoj.runner")

---Get the configured jj executable path
---@return string
local function get_jj_executable()
  local config = require("neoj.config")
  return config.get_jj_executable()
end

---@class JJCommandSetup
---@field flags table|nil
---@field options table|nil
---@field aliases table|nil
---@field short_opts table|nil

---@class JJCommand
---@field flags table
---@field options table
---@field aliases table
---@field short_opts table

---@class JJCommandBuilder
---@field args fun(...): self appends all params to cli as argument
---@field arguments fun(...): self alias for `args`
---@field arg_list fun(table): self unpacks table and uses items as cli arguments
---@field files fun(...): self any filepaths to append to the cli call
---@field paths fun(...): self alias for `files`
---@field input fun(string): self string to send to process via STDIN
---@field stdin fun(string): self alias for `input`
---@field prefix fun(string): self prefix for CLI call
---@field env fun(table): self key/value pairs to set as ENV variables for process
---@field in_pty fun(boolean): self should this be run in a PTY or not?
---@field call fun(CliCallOptions): ProcessResult

---@class CliCallOptions
---@field hidden boolean Is the command hidden from user?
---@field trim boolean remove blank lines from output?
---@field remove_ansi boolean remove ansi escape-characters from output?
---@field await boolean run synchronously if true
---@field long boolean is the command expected to be long running? (like describe with editor, rebase, etc)
---@field pty boolean run command in PTY?
---@field on_error fun(res: ProcessResult): boolean function to call if the process exits with status > 0

---@class JJCommandStatus: JJCommandBuilder
-- jj status has no additional flags for MVP

---@class JJCommandDiff: JJCommandBuilder
---@field summary self
---@field stat self
---@field git self
---@field revision fun(revset: string): self
---@field revisions fun(revset: string): self
---@field from fun(revset: string): self
---@field to fun(revset: string): self

---@class JJCommandDescribe: JJCommandBuilder
---@field message fun(msg: string): self
---@field stdin self
---@field no_edit self
---@field reset_author self
---@field revision fun(revset: string): self

---@class JJCommandLog: JJCommandBuilder
---@field revisions fun(revset: string): self
---@field template fun(template: string): self
---@field no_graph self
---@field limit fun(n: number): self

---@class JJCommandShow: JJCommandBuilder
---@field summary self
---@field stat self
---@field git self
---@field revision fun(revset: string): self

---@class JJCommandNew: JJCommandBuilder
---@field message fun(msg: string): self
---@field no_edit self
---@field revision fun(revset: string): self
---@field after fun(revset: string): self
---@field before fun(revset: string): self
---@field insert_after fun(revset: string): self
---@field insert_before fun(revset: string): self

---@class JJCommandBookmark: JJCommandBuilder
---@field create self
---@field delete self
---@field list self
---@field move self
---@field set self
---@field track self
---@field untrack self
---@field rename self
---@field allow_backwards self

---@class JJCommandRestore: JJCommandBuilder
---@field from fun(revset: string): self
---@field to fun(revset: string): self
---@field revision fun(revset: string): self

---@class JJCommandSquash: JJCommandBuilder
---@field revision fun(revset: string): self
---@field from fun(revset: string): self
---@field into fun(revset: string): self
---@field message fun(msg: string): self

---@class JJCommandRebase: JJCommandBuilder
---@field branch fun(revset: string): self
---@field source fun(revset: string): self
---@field revision fun(revset: string): self
---@field destination fun(revset: string): self

---@class JJCommandUndo: JJCommandBuilder

---@class JJCommandRedo: JJCommandBuilder

---@class JJCommandAbandon: JJCommandBuilder
---@field revision fun(revset: string): self

---@class JJCommandEdit: JJCommandBuilder
---@field revision fun(revset: string): self

---@class JJCommandGit: JJCommandBuilder
---@field fetch self
---@field push self
---@field clone self
---@field init self
---@field remote self
---@field import self
---@field export self

---@class JJCommandGitFetch: JJCommandBuilder
---@field remote fun(remote: string): self
---@field all_remotes self
---@field branch fun(branch: string): self

---@class JJCommandGitPush: JJCommandBuilder
---@field remote fun(remote: string): self
---@field bookmark fun(bookmark: string): self
---@field branch fun(branch: string): self
---@field all self
---@field deleted self
---@field dry_run self
---@field allow_empty_description self

---@class JJCommandGitRemote: JJCommandBuilder
---@field add self
---@field list self
---@field remove self
---@field rename self
---@field set_url self

---@class JJCommandConfig: JJCommandBuilder
---@field list self
---@field get fun(key: string): self
---@field set fun(key: string, value: string): self
---@field edit self
---@field path self
---@field user self
---@field repo self

---@class JJCommandRoot: JJCommandBuilder
-- jj root has no flags

---@class NeojJJCLI
---@field status       JJCommandStatus
---@field diff         JJCommandDiff
---@field describe     JJCommandDescribe
---@field log          JJCommandLog
---@field show         JJCommandShow
---@field new          JJCommandNew
---@field bookmark     JJCommandBookmark
---@field restore      JJCommandRestore
---@field squash       JJCommandSquash
---@field rebase       JJCommandRebase
---@field undo         JJCommandUndo
---@field redo         JJCommandRedo
---@field abandon      JJCommandAbandon
---@field edit         JJCommandEdit
---@field git          JJCommandGit
---@field config       JJCommandConfig
---@field root         JJCommandRoot
---@field workspace_root fun(dir: string):string
---@field jj_dir fun(dir: string):string
---@field is_jj_repo fun(dir: string):boolean
---@field history ProcessResult[]

---@param setup JJCommandSetup|nil
---@return JJCommand
local function config(setup)
  setup = setup or {}

  local command = {}
  command.flags = setup.flags or {}
  command.options = setup.options or {}
  command.aliases = setup.aliases or {}
  command.short_opts = setup.short_opts or {}

  return command
end

local configurations = {
  -- ============================================================================
  -- MVP COMMANDS (Phase 1)
  -- ============================================================================

  status = config {},

  -- init = config {
  --
  -- },

  diff = config {
    flags = {
      summary = "--summary",
      stat = "--stat",
      git = "--git",
    },
    short_opts = {
      revision = "-r",
      revisions = "-r",
      from = "-f",
      to = "-t",
    },
    aliases = {
      -- Single revision form (most common): jj diff -r @
      revision = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
      -- Alternate spelling
      revisions = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
      -- Range form: jj diff --from @ --to @-
      from = function(tbl)
        return function(revset)
          return tbl.args("--from", revset)
        end
      end,
      to = function(tbl)
        return function(revset)
          return tbl.args("--to", revset)
        end
      end,
    },
  },

  describe = config {
    flags = {
      stdin = "--stdin",
      no_edit = "--no-edit",
      reset_author = "--reset-author",
    },
    short_opts = {
      message = "-m",
      revision = "-r",
    },
    aliases = {
      message = function(tbl)
        return function(msg)
          return tbl.args("-m", msg)
        end
      end,
      revision = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
    },
  },

  log = config {
    flags = {
      no_graph = "--no-graph",
    },
    short_opts = {
      revisions = "-r",
      template = "-T",
      limit = "-n",
    },
    aliases = {
      revisions = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
      template = function(tbl)
        return function(template)
          return tbl.args("-T", template)
        end
      end,
      limit = function(tbl)
        return function(n)
          return tbl.args("-n", tostring(n))
        end
      end,
    },
  },

  show = config {
    flags = {
      summary = "--summary",
      stat = "--stat",
      git = "--git",
    },
    short_opts = {
      revision = "-r",
    },
    aliases = {
      revision = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
    },
  },

  new = config {
    flags = {
      no_edit = "--no-edit",
    },
    short_opts = {
      message = "-m",
      revision = "-r",
      after = "-A",
      before = "-B",
    },
    aliases = {
      message = function(tbl)
        return function(msg)
          return tbl.args("-m", msg)
        end
      end,
      revision = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
      after = function(tbl)
        return function(revset)
          return tbl.args("-A", revset)
        end
      end,
      before = function(tbl)
        return function(revset)
          return tbl.args("-B", revset)
        end
      end,
      insert_after = function(tbl)
        return function(revset)
          return tbl.args("--insert-after", revset)
        end
      end,
      insert_before = function(tbl)
        return function(revset)
          return tbl.args("--insert-before", revset)
        end
      end,
    },
  },

  -- ============================================================================
  -- PHASE 2+ COMMANDS
  -- ============================================================================

  restore = config {
    short_opts = {
      from = "-f",
      to = "-t",
      revision = "-r",
    },
    aliases = {
      from = function(tbl)
        return function(revset)
          return tbl.args("--from", revset)
        end
      end,
      to = function(tbl)
        return function(revset)
          return tbl.args("--to", revset)
        end
      end,
      revision = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
    },
  },

  bookmark = config {
    flags = {
      create = "create",
      delete = "delete",
      list = "list",
      move = "move",
      set = "set",
      track = "track",
      untrack = "untrack",
      rename = "rename",
      allow_backwards = "--allow-backwards",
    },
  },

  squash = config {
    short_opts = {
      revision = "-r",
      from = "-f",
      into = "-t",
      message = "-m",
    },
    aliases = {
      revision = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
      from = function(tbl)
        return function(revset)
          return tbl.args("-f", revset)
        end
      end,
      into = function(tbl)
        return function(revset)
          return tbl.args("-t", revset)
        end
      end,
      message = function(tbl)
        return function(msg)
          return tbl.args("-m", msg)
        end
      end,
    },
  },

  rebase = config {
    short_opts = {
      branch = "-b",
      source = "-s",
      revision = "-r",
      destination = "-d",
    },
    aliases = {
      branch = function(tbl)
        return function(revset)
          return tbl.args("-b", revset)
        end
      end,
      source = function(tbl)
        return function(revset)
          return tbl.args("-s", revset)
        end
      end,
      revision = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
      destination = function(tbl)
        return function(revset)
          return tbl.args("-d", revset)
        end
      end,
    },
  },

  abandon = config {
    short_opts = {
      revision = "-r",
    },
    aliases = {
      revision = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
    },
  },

  edit = config {
    short_opts = {
      revision = "-r",
    },
    aliases = {
      revision = function(tbl)
        return function(revset)
          return tbl.args("-r", revset)
        end
      end,
    },
  },

  undo = config {},

  redo = config {},

  -- ============================================================================
  -- GIT INTEROP COMMANDS
  -- ============================================================================

  git = config {
    flags = {
      fetch = "fetch",
      push = "push",
      clone = "clone",
      init = "init",
      remote = "remote",
      import = "import",
      export = "export",
    },
  },

  -- Note: These are subcommands of `jj git`, so they'll be accessed via
  -- jj.cli.git.fetch... builder pattern
  ["git-fetch"] = config {
    flags = {
      all_remotes = "--all-remotes",
    },
    options = {
      remote = "--remote",
    },
    short_opts = {
      branch = "-b",
    },
    aliases = {
      remote = function(tbl)
        return function(remote)
          return tbl.args("--remote", remote)
        end
      end,
      branch = function(tbl)
        return function(branch)
          return tbl.args("-b", branch)
        end
      end,
    },
  },

  ["git-push"] = config {
    flags = {
      all = "--all",
      deleted = "--deleted",
      dry_run = "--dry-run",
      allow_empty_description = "--allow-empty-description",
    },
    options = {
      remote = "--remote",
    },
    short_opts = {
      bookmark = "-b",
      branch = "-b", -- alias for bookmark
    },
    aliases = {
      remote = function(tbl)
        return function(remote)
          return tbl.args("--remote", remote)
        end
      end,
      bookmark = function(tbl)
        return function(bookmark)
          return tbl.args("-b", bookmark)
        end
      end,
      branch = function(tbl)
        return function(branch)
          return tbl.args("-b", branch)
        end
      end,
    },
  },

  ["git-remote"] = config {
    flags = {
      add = "add",
      list = "list",
      remove = "remove",
      rename = "rename",
      set_url = "set-url",
    },
  },

  -- ============================================================================
  -- CONFIG COMMANDS
  -- ============================================================================

  config = config {
    flags = {
      list = "list",
      edit = "edit",
      path = "path",
      user = "--user",
      repo = "--repo",
    },
    aliases = {
      get = function(tbl)
        return function(key)
          return tbl.args("get", key)
        end
      end,
      set = function(tbl)
        return function(key, value)
          return tbl.args("set", key, value)
        end
      end,
    },
  },

  -- ============================================================================
  -- UTILITY COMMANDS
  -- ============================================================================

  root = config {},
}

--- Get workspace root directory
--- NOTE: Use require("neoj.lib.jj").repo.workspace_root instead of calling this directly.
--- repo.workspace_root is cached and used by all other library functions.
---@param dir string
---@return string Absolute path of workspace root
local function workspace_root(dir)
  local cmd = { get_jj_executable(), "-R", dir, "root" }
  local result = vim.system(cmd, { text = true }):wait()

  if result.code ~= 0 then
    return ""
  end

  return Path:new(vim.trim(result.stdout)):absolute()
end

--- Get .jj directory path
---@param dir string
---@return string Absolute path of `.jj/` directory
local function jj_dir(dir)
  local root = workspace_root(dir)
  if root == "" then
    return ""
  end

  return Path:new(root, ".jj"):absolute()
end

--- Check if directory is inside a jj repository
---@param dir string
---@return boolean
local function is_jj_repo(dir)
  local cmd = { get_jj_executable(), "-R", dir, "root" }
  local result = vim.system(cmd):wait()

  return result.code == 0
end

local k_state = {}
local k_config = {}
local k_command = {}

local mt_builder = {
  __index = function(tbl, action)
    if action == "args" or action == "arguments" then
      return function(...)
        for _, v in ipairs { ... } do
          table.insert(tbl[k_state].arguments, v)
        end
        return tbl
      end
    end

    if action == "arg_list" then
      return function(args)
        for _, v in ipairs(args) do
          table.insert(tbl[k_state].arguments, v)
        end
        return tbl
      end
    end

    if action == "files" or action == "paths" then
      return function(...)
        for _, v in ipairs { ... } do
          table.insert(tbl[k_state].files, v)
        end
        return tbl
      end
    end

    if action == "input" or action == "stdin" then
      return function(value)
        tbl[k_state].input = value
        return tbl
      end
    end

    if action == "prefix" then
      return function(x)
        tbl[k_state].prefix = x
        return tbl
      end
    end

    if action == "env" then
      return function(cfg)
        for k, v in pairs(cfg) do
          tbl[k_state].env[k] = v
        end
        return tbl
      end
    end

    if action == "in_pty" then
      return function(in_pty)
        tbl[k_state].in_pty = in_pty
        return tbl
      end
    end

    if tbl[k_config].flags[action] then
      table.insert(tbl[k_state].options, tbl[k_config].flags[action])
      return tbl
    end

    if tbl[k_config].options[action] then
      return function(value)
        if value then
          table.insert(tbl[k_state].options, string.format("%s=%s", tbl[k_config].options[action], value))
        else
          table.insert(tbl[k_state].options, tbl[k_config].options[action])
        end
        return tbl
      end
    end

    if tbl[k_config].short_opts[action] then
      return function(value)
        table.insert(tbl[k_state].options, tbl[k_config].short_opts[action])
        table.insert(tbl[k_state].options, value)
        return tbl
      end
    end

    if tbl[k_config].aliases[action] then
      return tbl[k_config].aliases[action](tbl, tbl[k_state])
    end

    error("unknown field: " .. action)
  end,
  __tostring = function(tbl)
    return string.format(
      "jj %s %s %s -- %s",
      tbl[k_command],
      table.concat(tbl[k_state].options, " "),
      table.concat(tbl[k_state].arguments, " "),
      table.concat(tbl[k_state].files, " ")
    )
  end,
  __call = function(tbl, ...)
    return tbl.call(...)
  end,
}

local function new_builder(subcommand)
  local configuration = configurations[subcommand]
  if not configuration then
    error("Command not found: " .. subcommand)
  end

  local state = {
    options = {},
    arguments = {},
    files = {},
    input = nil,
    in_pty = false,
    env = {},
  }

  local function to_process(opts)
    local cmd = {}

    for _, o in ipairs(state.options) do
      table.insert(cmd, o)
    end

    for _, arg in ipairs(state.arguments) do
      if arg ~= "" then
        table.insert(cmd, arg)
      end
    end

    if #state.files > 0 then
      table.insert(cmd, "--")

      for _, f in ipairs(state.files) do
        table.insert(cmd, f)
      end
    end

    if state.prefix then
      table.insert(cmd, 1, state.prefix)
    end

    if state.input and cmd[#cmd] ~= "-" then
      table.insert(cmd, "-")
    end

    -- Build final command
    -- Note: jj has fewer global flags than git
    cmd = util.merge(
      {
        get_jj_executable(),
        "--color=always", -- Always use color (like git)
        "--no-pager", -- Disable pager for programmatic use
        subcommand,
      },
      cmd
    )

    return process.new {
      cmd = cmd,
      cwd = jj.repo.workspace_root,
      env = state.env,
      input = state.input,
      on_error = opts.on_error,
      pty = state.in_pty,
      suppress_console = not not (opts.hidden or opts.long),
      user_command = false,
    }
  end

  ---@return CliCallOptions
  local function make_options(options)
    local opts = vim.tbl_extend("keep", (options or {}), {
      hidden = false,
      trim = true,
      remove_ansi = true,
      await = false,
      long = false,
      pty = false,
    })

    if opts.pty then
      opts.await = false
    end

    opts.on_error = function(res)
      -- When aborting or canceling editor, don't alert
      for _, line in ipairs(res.stdout) do
        if
          line:match("^hint: Waiting for your editor to close the file...")
          or line:match("error: there was a problem with the editor")
        then
          return false
        end
      end

      -- Common jj errors that shouldn't alert
      if res.stderr[1] and res.stderr[1]:match("^Error: No workspace root found") then
        return false
      end

      return not opts.ignore_error
    end

    return opts
  end

  return setmetatable({
    [k_state] = state,
    [k_config] = configuration,
    [k_command] = subcommand,
    to_process = to_process,
    call = function(options)
      local opts = make_options(options)
      local p = to_process(opts)

      return runner.call(p, opts)
    end,
  }, mt_builder)
end

local meta = {
  __index = function(_, key)
    if configurations[key] then
      return new_builder(key)
    end

    error("unknown field: " .. key)
  end,
}

local cli = setmetatable({
  history = runner.history,
  workspace_root = workspace_root,
  jj_dir = jj_dir,
  is_jj_repo = is_jj_repo,
}, meta)

return cli
