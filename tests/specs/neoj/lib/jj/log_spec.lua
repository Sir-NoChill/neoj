local eq = assert.are.same
local jj_log = require("neoj.lib.jj.log")
local jj_harness = require("tests.util.jj_harness")
local in_prepared_jj_repo = jj_harness.in_prepared_jj_repo

describe("jj log", function()
  describe("list", function()
    it(
      "returns array of CommitLogEntry",
      in_prepared_jj_repo(function()
        local entries = jj_log.list({ limit = 10 })

        assert.is_not_nil(entries)
        assert.is_true(#entries > 0, "should return at least one entry")
        assert.is_table(entries[1])
      end)
    )

    it(
      "each entry has required fields",
      in_prepared_jj_repo(function()
        local entries = jj_log.list({ limit = 1 })
        assert.is_true(#entries >= 1)
        local entry = entries[1]

        assert.is_not_nil(entry.change_id)
        assert.is_not_nil(entry.commit_id)
        assert.is_not_nil(entry.message)
        assert.is_not_nil(entry.description)
        assert.is_table(entry.bookmarks)
        assert.is_not_nil(entry.subject)
        assert.is_not_nil(entry.abbreviated_commit)
        assert.is_not_nil(entry.abbreviated_change)
      end)
    )

    it(
      "respects limit parameter",
      in_prepared_jj_repo(function(root_dir)
        -- Create several changes
        for i = 1, 5 do
          jj_harness.write_file(root_dir .. "/file" .. i .. ".txt", "content")
          jj_harness.describe_change("Change " .. i)
          jj_harness.new_change()
        end

        local entries = jj_log.list({ limit = 3 })
        assert.is_true(#entries <= 3, "should respect limit")
      end)
    )

    it(
      "handles changes with no bookmarks",
      in_prepared_jj_repo(function()
        local entries = jj_log.list({ revset = "@" })
        assert.is_true(#entries >= 1)
        local entry = entries[1]
        assert.is_table(entry.bookmarks)
      end)
    )

    it(
      "parses descriptions correctly",
      in_prepared_jj_repo(function()
        jj_harness.describe_change("My custom description")

        local entries = jj_log.list({ revset = "@", limit = 1 })
        assert.is_true(#entries >= 1)
        eq("My custom description", entries[1].message)
      end)
    )
  end)

  describe("recent", function()
    it(
      "returns recent changes",
      in_prepared_jj_repo(function()
        local entries = jj_log.recent(5)
        assert.is_not_nil(entries)
        assert.is_true(#entries > 0, "should return at least one entry")
      end)
    )

    it(
      "respects limit parameter",
      in_prepared_jj_repo(function(root_dir)
        for i = 1, 5 do
          jj_harness.write_file(root_dir .. "/file" .. i .. ".txt", "content")
          jj_harness.describe_change("Change " .. i)
          jj_harness.new_change()
        end

        local entries = jj_log.recent(3)
        assert.is_true(#entries <= 3, "should respect limit")
      end)
    )

    it(
      "includes ancestor chain",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.describe_change("Parent change")
        jj_harness.new_change()
        jj_harness.describe_change("Child change")

        local entries = jj_log.recent(10)
        assert.is_true(#entries >= 2, "should include parent and child")
      end)
    )
  end)

  describe("for_range", function()
    it(
      "returns log for specific revset",
      in_prepared_jj_repo(function()
        local entries = jj_log.for_range("::@", 10)
        assert.is_not_nil(entries)
        assert.is_true(#entries > 0)
      end)
    )

    it(
      "returns single entry for @ revset",
      in_prepared_jj_repo(function()
        local entries = jj_log.for_range("@", 10)
        assert.is_not_nil(entries)
        eq(1, #entries)
      end)
    )
  end)
end)
