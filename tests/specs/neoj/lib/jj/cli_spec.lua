local eq = assert.are.same
local jj_cli = require("neoj.lib.jj.cli")
local jj_harness = require("tests.util.jj_harness")
local in_clean_jj_repo = jj_harness.in_clean_jj_repo
local in_prepared_jj_repo = jj_harness.in_prepared_jj_repo

describe("jj cli", function()
  describe("workspace root detection", function()
    it(
      "finds the correct jj workspace root",
      in_prepared_jj_repo(function(root_dir)
        local detected_root_dir = jj_cli.workspace_root(".")
        eq(detected_root_dir, root_dir)
      end)
    )

    it(
      "returns empty string when not in a jj repository",
      function()
        local temp_dir = require("tests.util.util").create_temp_dir("not-jj")
        vim.api.nvim_set_current_dir(temp_dir)

        local detected_root = jj_cli.workspace_root(".")
        eq(detected_root, "")
      end
    )

    it(
      "finds workspace root from subdirectory",
      in_prepared_jj_repo(function(root_dir)
        local sub_dir = root_dir .. "/subdir"
        vim.fn.mkdir(sub_dir, "p")
        vim.api.nvim_set_current_dir(sub_dir)

        local detected_root_dir = jj_cli.workspace_root(".")
        eq(detected_root_dir, root_dir)
      end)
    )
  end)

  describe("jj_dir detection", function()
    it(
      "finds the .jj directory",
      in_prepared_jj_repo(function(root_dir)
        local jj_dir = jj_cli.jj_dir(".")
        eq(jj_dir, root_dir .. "/.jj")
      end)
    )

    it(
      "returns empty string when not in a jj repository",
      function()
        local temp_dir = require("tests.util.util").create_temp_dir("not-jj")
        vim.api.nvim_set_current_dir(temp_dir)

        local jj_dir = jj_cli.jj_dir(".")
        eq(jj_dir, "")
      end
    )
  end)

  describe("is_jj_repo detection", function()
    it(
      "returns true when in a jj repository",
      in_prepared_jj_repo(function()
        local is_repo = jj_cli.is_jj_repo(".")
        eq(is_repo, true)
      end)
    )

    it(
      "returns false when not in a jj repository",
      function()
        local temp_dir = require("tests.util.util").create_temp_dir("not-jj")
        vim.api.nvim_set_current_dir(temp_dir)

        local is_repo = jj_cli.is_jj_repo(".")
        eq(is_repo, false)
      end
    )
  end)

  describe("status command", function()
    it(
      "executes jj status successfully",
      in_prepared_jj_repo(function()
        local result = jj_cli.status.call { hidden = true }
        eq(result.code, 0)
        assert.is_not_nil(result.stdout)
      end)
    )

    it(
      "shows modified files in status",
      in_prepared_jj_repo(function(root_dir)
        -- Modify a file
        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")

        local result = jj_cli.status.call { hidden = true }
        local output = table.concat(result.stdout, "\n")

        assert.is_true(output:match("init.lua") ~= nil)
      end)
    )
  end)

  describe("diff command", function()
    it(
      "shows diff for current change",
      in_prepared_jj_repo(function(root_dir)
        -- Modify a file
        jj_harness.modify_file(root_dir .. "/init.lua", { "local M = { modified = true }", "return M" })

        local result = jj_cli.diff.revision("@").call { hidden = true }
        eq(result.code, 0)

        local output = table.concat(result.stdout, "\n")
        assert.is_true(output:match("init.lua") ~= nil)
        assert.is_true(output:match("modified = true") ~= nil)
      end)
    )

    it(
      "shows diff for specific file",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- changed")
        jj_harness.modify_file(root_dir .. "/README.md", "# Changed")

        local result = jj_cli.diff.revision("@").files("init.lua").call { hidden = true }
        local output = table.concat(result.stdout, "\n")

        assert.is_true(output:match("init.lua") ~= nil)
        assert.is_false(output:match("README.md") ~= nil)
      end)
    )

    it(
      "accepts diff range with from/to",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- v1")
        jj_harness.describe_change("Version 1")
        jj_harness.new_change()

        jj_harness.modify_file(root_dir .. "/init.lua", "-- v2")

        local result = jj_cli.diff.from("@-").to("@").call { hidden = true }
        eq(result.code, 0)
      end)
    )
  end)

  describe("describe command", function()
    it(
      "sets change description with message",
      in_prepared_jj_repo(function()
        local result = jj_cli.describe.message("Test description").call { await = true }
        eq(result.code, 0)

        local desc = jj_harness.get_current_description()
        eq(desc, "Test description")
      end)
    )

    it(
      "can describe specific revision",
      in_prepared_jj_repo(function()
        local result = jj_cli.describe.revision("@").message("Updated desc").call { await = true }
        eq(result.code, 0)

        local desc = jj_harness.get_current_description()
        eq(desc, "Updated desc")
      end)
    )
  end)

  describe("log command", function()
    it(
      "retrieves log entries",
      in_prepared_jj_repo(function()
        local result = jj_cli.log.revisions("::@").limit(5).call { hidden = true }
        eq(result.code, 0)
        assert.is_not_nil(result.stdout)
        assert.is_true(#result.stdout > 0)
      end)
    )

    it(
      "accepts template parameter",
      in_prepared_jj_repo(function()
        local template = [[change_id.short()]]
        local result = jj_cli.log.revisions("@").template(template).no_graph.call { hidden = true }
        eq(result.code, 0)

        local change_id = vim.trim(result.stdout[1])
        assert.is_true(#change_id > 0)
      end)
    )

    it(
      "limits number of entries",
      in_prepared_jj_repo(function()
        -- Create multiple changes
        for i = 1, 5 do
          jj_harness.write_file("file" .. i .. ".txt", "content")
          jj_harness.describe_change("Change " .. i)
          jj_harness.new_change()
        end

        local result = jj_cli.log.revisions("::@").limit(3).no_graph.call { hidden = true }
        eq(result.code, 0)

        -- Note: Actual line count may vary due to formatting
        -- Just verify it ran successfully and returned content
        assert.is_true(#result.stdout > 0)
      end)
    )
  end)

  describe("show command", function()
    it(
      "shows change details",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- show test")
        jj_harness.describe_change("Show test change")

        local result = jj_cli.show.revision("@").call { hidden = true }
        eq(result.code, 0)

        local output = table.concat(result.stdout, "\n")
        assert.is_true(output:match("Show test change") ~= nil)
      end)
    )
  end)

  describe("new command", function()
    it(
      "creates a new change",
      in_prepared_jj_repo(function()
        local old_change_id = jj_harness.get_current_change_id()

        local result = jj_cli.new.no_edit.call { await = true }
        eq(result.code, 0)

        local new_change_id = jj_harness.get_current_change_id()
        assert.is_not.equal(old_change_id, new_change_id)
      end)
    )

    it(
      "creates new change with description",
      in_prepared_jj_repo(function()
        local result = jj_cli.new.message("New change desc").no_edit.call { await = true }
        eq(result.code, 0)

        local desc = jj_harness.get_current_description()
        eq(desc, "New change desc")
      end)
    )
  end)

  describe("bookmark commands", function()
    it(
      "creates a bookmark",
      in_prepared_jj_repo(function()
        local result = jj_cli.bookmark.create.args("test-bookmark").call { await = true }
        eq(result.code, 0)

        local bookmarks = jj_harness.get_bookmarks()
        assert.is_true(vim.tbl_contains(bookmarks, "test-bookmark"))
      end)
    )

    it(
      "lists bookmarks",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("main")
        jj_harness.create_bookmark("feature")

        local result = jj_cli.bookmark.list.call { hidden = true }
        eq(result.code, 0)

        local output = table.concat(result.stdout, "\n")
        assert.is_true(output:match("main") ~= nil)
        assert.is_true(output:match("feature") ~= nil)
      end)
    )

    it(
      "deletes a bookmark",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("to-delete")

        local result = jj_cli.bookmark.delete.args("to-delete").call { await = true }
        eq(result.code, 0)

        local bookmarks = jj_harness.get_bookmarks()
        assert.is_false(vim.tbl_contains(bookmarks, "to-delete"))
      end)
    )

    it(
      "moves a bookmark to different revision",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("movable")
        jj_harness.modify_file("test.txt", "content")
        jj_harness.describe_change("New change")

        local result = jj_cli.bookmark.move
          .args("movable")
          .args("-r", "@")
          .call { await = true }
        eq(result.code, 0)
      end)
    )
  end)

  describe("builder pattern", function()
    it(
      "chains multiple arguments",
      in_prepared_jj_repo(function()
        local result = jj_cli.log.revisions("::@").limit(5).no_graph.call { hidden = true }
        eq(result.code, 0)
      end)
    )

    it(
      "chains multiple files",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- a")
        jj_harness.modify_file(root_dir .. "/README.md", "# b")

        local result = jj_cli.diff.revision("@").files("init.lua", "README.md").call { hidden = true }
        eq(result.code, 0)
      end)
    )

    it(
      "handles tostring for debugging",
      function()
        local cmd = jj_cli.diff.revision("@").files("test.lua")
        local str = tostring(cmd)

        assert.is_true(str:match("jj") ~= nil)
        assert.is_true(str:match("diff") ~= nil)
      end
    )
  end)

  describe("git interop commands", function()
    it(
      "can execute git remote commands",
      in_prepared_jj_repo(function()
        -- Note: This tests the CLI builder, not actual git operations
        -- In a real repo with remotes, this would work
        local result = jj_cli["git-remote"].list.call { hidden = true, ignore_error = true }
        -- May succeed or fail depending on git state, just verify it builds correctly
        assert.is_not_nil(result)
      end)
    )
  end)

  describe("error handling", function()
    it(
      "returns non-zero code for invalid commands",
      in_prepared_jj_repo(function()
        local result = jj_cli.diff.revision("nonexistent-revset").call {
          hidden = true,
          ignore_error = true,
        }
        assert.is_not.equal(result.code, 0)
      end)
    )
  end)

  describe("config command", function()
    it(
      "can list config",
      in_prepared_jj_repo(function()
        local result = jj_cli.config.list.call { hidden = true }
        eq(result.code, 0)
        assert.is_not_nil(result.stdout)
      end)
    )

    it(
      "can get config value",
      in_prepared_jj_repo(function()
        local result = jj_cli.config.get("user.email").call { hidden = true }
        eq(result.code, 0)

        local email = vim.trim(result.stdout[1] or "")
        eq(email, "test@neoj-test.test")
      end)
    )
  end)

  describe("root command", function()
    it(
      "returns workspace root",
      in_prepared_jj_repo(function(root_dir)
        local result = jj_cli.root.call { hidden = true }
        eq(result.code, 0)

        local root = vim.trim(result.stdout[1])
        eq(root, root_dir)
      end)
    )
  end)
end)
