local eq = assert.are.same
local jj_diff = require("neoj.lib.jj.diff")
local jj_harness = require("tests.util.jj_harness")
local in_prepared_jj_repo = jj_harness.in_prepared_jj_repo

describe("jj diff", function()
  -- NOTE: These tests will fail until diff.lua TODOs are implemented

  describe("parse", function()
    it(
      "parses unified diff output",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", { "local M = { modified = true }", "return M" })

        local diff_output = jj_harness.get_jj_diff("init.lua")

        -- TODO: Implement and uncomment
        -- local parsed = jj_diff.parse(diff_output, {})

        -- assert.is_not_nil(parsed)
        -- assert.is_not_nil(parsed.hunks)
        -- assert.is_true(#parsed.hunks > 0)
      end)
    )

    it(
      "extracts diff stats",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", {
          "local M = {}",
          "-- Added line 1",
          "-- Added line 2",
          "return M",
        })

        local diff_output = jj_harness.get_jj_diff("init.lua")

        -- TODO: Implement and uncomment
        -- local parsed = jj_diff.parse(diff_output, {})
        -- assert.is_not_nil(parsed.stats)
        -- assert.is_not_nil(parsed.stats.additions)
        -- assert.is_not_nil(parsed.stats.deletions)
      end)
    )

    it(
      "builds hunks with correct line ranges",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", { "local M = {}", "-- new line", "return M" })

        local diff_output = jj_harness.get_jj_diff("init.lua")

        -- TODO: Implement and uncomment
        -- local parsed = jj_diff.parse(diff_output, {})
        -- local hunk = parsed.hunks[1]

        -- Hunk should have:
        -- assert.is_not_nil(hunk.index_from)
        -- assert.is_not_nil(hunk.index_len)
        -- assert.is_not_nil(hunk.disk_from)
        -- assert.is_not_nil(hunk.disk_len)
        -- assert.is_table(hunk.lines)
      end)
    )
  end)

  describe("build", function()
    it(
      "builds diff for working_copy section",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")

        local item = {
          name = "init.lua",
        }

        -- TODO: Implement and uncomment
        -- jj_diff.build("working_copy", item)

        -- assert.is_not_nil(item.diff)
        -- assert.is_not_nil(item.diff.hunks)
      end)
    )

    it(
      "builds diff for specific file",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- a")
        jj_harness.modify_file(root_dir .. "/README.md", "# b")

        local item = {
          name = "init.lua",
        }

        -- TODO: Implement and uncomment
        -- jj_diff.build("working_copy", item)

        -- Diff should only include init.lua, not README.md
        -- local diff_text = table.concat(item.diff.lines, "\n")
        -- assert.is_true(diff_text:match("init.lua") ~= nil)
        -- assert.is_false(diff_text:match("README.md") ~= nil)
      end)
    )

    it(
      "handles untracked files",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.write_file(root_dir .. "/new.lua", "-- new file")

        local item = {
          name = "new.lua",
        }

        -- TODO: Implement and uncomment
        -- jj_diff.build("untracked", item)

        -- For untracked/new files, diff should show entire file as additions
        -- assert.is_not_nil(item.diff)
      end)
    )

    it(
      "handles deleted files",
      in_prepared_jj_repo(function(root_dir)
        -- File exists initially
        local deleted_file = root_dir .. "/module.lua"
        jj_harness.delete_file(deleted_file)

        local item = {
          name = "module.lua",
        }

        -- TODO: Implement and uncomment
        -- jj_diff.build("working_copy", item)

        -- Diff should show entire file as deletions
        -- assert.is_not_nil(item.diff)
      end)
    )
  end)

  describe("diff format compatibility", function()
    it(
      "produces same format as git unified diff",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", { "local M = {}", "-- comment", "return M" })

        local jj_diff_output = jj_harness.get_jj_diff("init.lua")

        -- Verify unified diff format markers
        local output_text = table.concat(jj_diff_output, "\n")
        assert.is_true(output_text:match("diff %-%-git") ~= nil)
        assert.is_true(output_text:match("@@ ") ~= nil)
        assert.is_true(output_text:match("^%-") ~= nil or output_text:match("^%+") ~= nil)
      end)
    )

    it(
      "can be parsed by git diff parser",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Verify that jj diff output can be parsed by same
        -- functions used for git diff
        -- This is important since we're copying the parsing logic
      end)
    )
  end)
end)
