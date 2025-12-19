local eq = assert.are.same
local jj_diff = require("neoj.lib.jj.diff")
local jj_harness = require("tests.util.jj_harness")
local in_prepared_jj_repo = jj_harness.in_prepared_jj_repo

describe("jj diff", function()
  describe("parse", function()
    it(
      "parses unified diff output",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", { "local M = { modified = true }", "return M" })

        local diff_output = jj_harness.get_jj_diff("init.lua")
        local parsed = jj_diff.parse(diff_output, {})

        assert.is_not_nil(parsed)
        assert.is_not_nil(parsed.hunks)
        assert.is_true(#parsed.hunks > 0, "should have at least one hunk")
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
        local parsed = jj_diff.parse(diff_output, {})

        assert.is_not_nil(parsed.stats)
        assert.is_not_nil(parsed.stats.additions)
        assert.is_not_nil(parsed.stats.deletions)
      end)
    )

    it(
      "builds hunks with correct line ranges",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", { "local M = {}", "-- new line", "return M" })

        local diff_output = jj_harness.get_jj_diff("init.lua")
        local parsed = jj_diff.parse(diff_output, {})
        local hunk = parsed.hunks[1]

        assert.is_not_nil(hunk.index_from)
        assert.is_not_nil(hunk.index_len)
        assert.is_not_nil(hunk.disk_from)
        assert.is_not_nil(hunk.disk_len)
        assert.is_table(hunk.lines)
        assert.is_true(#hunk.lines > 0, "hunk should have lines")
      end)
    )

    it(
      "identifies modified file kind",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")

        local diff_output = jj_harness.get_jj_diff("init.lua")
        local parsed = jj_diff.parse(diff_output, {})

        eq("modified", parsed.kind)
        assert.is_not_nil(parsed.file)
        assert.is_true(parsed.file:match("init.lua") ~= nil, "file should be init.lua")
      end)
    )

    it(
      "identifies new file kind",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.write_file(root_dir .. "/brand_new.lua", "-- brand new")

        local diff_output = jj_harness.get_jj_diff("brand_new.lua")
        local parsed = jj_diff.parse(diff_output, {})

        eq("new file", parsed.kind)
      end)
    )

    it(
      "identifies deleted file kind",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.delete_file(root_dir .. "/module.lua")

        local diff_output = jj_harness.get_jj_diff("module.lua")
        local parsed = jj_diff.parse(diff_output, {})

        eq("deleted file", parsed.kind)
      end)
    )

    it(
      "computes hunk hashes",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")

        local diff_output = jj_harness.get_jj_diff("init.lua")
        local parsed = jj_diff.parse(diff_output, {})

        assert.is_not_nil(parsed.hunks[1].hash)
        assert.is_string(parsed.hunks[1].hash)
        assert.is_true(#parsed.hunks[1].hash > 0)
      end)
    )
  end)

  describe("build", function()
    it(
      "builds diff for working_copy section via metatable",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")

        local item = { name = "init.lua" }
        jj_diff.build("working_copy", item)

        -- Diff is lazy-loaded via metatable
        local diff = item.diff
        assert.is_not_nil(diff)
        assert.is_not_nil(diff.hunks)
        assert.is_true(#diff.hunks > 0)
      end)
    )

    it(
      "builds diff for specific file only",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- a")
        jj_harness.modify_file(root_dir .. "/README.md", "# b")

        local item = { name = "init.lua" }
        jj_diff.build("working_copy", item)

        local diff = item.diff
        assert.is_not_nil(diff)
        eq("init.lua", diff.file)
      end)
    )

    it(
      "handles deleted files",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.delete_file(root_dir .. "/module.lua")

        local item = { name = "module.lua" }
        jj_diff.build("working_copy", item)

        local diff = item.diff
        assert.is_not_nil(diff)
        eq("deleted file", diff.kind)
      end)
    )
  end)

  describe("diff format compatibility", function()
    it(
      "produces same format as git unified diff",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", { "local M = {}", "-- comment", "return M" })

        local jj_diff_output = jj_harness.get_jj_diff("init.lua")

        local output_text = table.concat(jj_diff_output, "\n")
        assert.is_true(output_text:match("diff %-%-git") ~= nil, "should have diff --git header")
        assert.is_true(output_text:match("@@ ") ~= nil, "should have @@ hunk marker")
      end)
    )

    it(
      "can be parsed by the diff parser",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", { "local M = {}", "-- comment", "return M" })

        local jj_diff_output = jj_harness.get_jj_diff("init.lua")
        local parsed = jj_diff.parse(jj_diff_output, {})

        assert.is_not_nil(parsed)
        assert.is_not_nil(parsed.hunks)
        assert.is_true(#parsed.hunks > 0)
        assert.is_not_nil(parsed.file)
      end)
    )
  end)
end)
