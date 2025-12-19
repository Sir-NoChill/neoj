local eq = assert.are.same
local jj_bookmark = require("neoj.lib.jj.bookmark")
local jj_harness = require("tests.util.jj_harness")
local in_prepared_jj_repo = jj_harness.in_prepared_jj_repo

describe("jj bookmark", function()
  describe("get_all_bookmarks", function()
    it(
      "returns empty list when no bookmarks exist",
      in_prepared_jj_repo(function()
        local bookmarks = jj_bookmark.get_all_bookmarks()
        assert.is_table(bookmarks)
        eq(0, #bookmarks)
      end)
    )

    it(
      "returns bookmark names",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("main")
        jj_harness.create_bookmark("feature")

        local bookmarks = jj_bookmark.get_all_bookmarks()
        assert.is_table(bookmarks)
        assert.is_true(#bookmarks >= 2)
        assert.is_true(vim.tbl_contains(bookmarks, "main"))
        assert.is_true(vim.tbl_contains(bookmarks, "feature"))
      end)
    )
  end)

  describe("get_bookmark_info", function()
    it(
      "returns detailed bookmark info",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("test-bookmark")

        local bookmarks = jj_bookmark.get_bookmark_info()
        assert.is_true(#bookmarks >= 1)

        local found = false
        for _, b in ipairs(bookmarks) do
          if b.name == "test-bookmark" then
            found = true
            assert.is_not_nil(b.change_id)
            assert.is_not_nil(b.commit_id)
            break
          end
        end
        assert.is_true(found, "should find test-bookmark")
      end)
    )
  end)

  describe("create", function()
    it(
      "creates bookmark at current change",
      in_prepared_jj_repo(function()
        jj_bookmark.create("new-bookmark")

        local bookmarks = jj_harness.get_bookmarks()
        assert.is_true(vim.tbl_contains(bookmarks, "new-bookmark"))
      end)
    )

    it(
      "creates bookmark at specific revision",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/file.txt", "content")
        jj_harness.describe_change("First")
        jj_harness.new_change()

        jj_bookmark.create("at-previous", "@-")

        local bookmarks = jj_harness.get_bookmarks()
        assert.is_true(vim.tbl_contains(bookmarks, "at-previous"))
      end)
    )
  end)

  describe("delete", function()
    it(
      "deletes existing bookmark",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("to-delete")
        local before = jj_harness.get_bookmarks()
        assert.is_true(vim.tbl_contains(before, "to-delete"))

        jj_bookmark.delete("to-delete")

        local after = jj_harness.get_bookmarks()
        assert.is_false(vim.tbl_contains(after, "to-delete"))
      end)
    )
  end)

  describe("rename", function()
    it(
      "renames existing bookmark",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("old-name")

        jj_bookmark.rename("old-name", "new-name")

        local bookmarks = jj_harness.get_bookmarks()
        assert.is_false(vim.tbl_contains(bookmarks, "old-name"))
        assert.is_true(vim.tbl_contains(bookmarks, "new-name"))
      end)
    )
  end)

  describe("current", function()
    it(
      "returns bookmarks at current change",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("at-current")

        local current = jj_bookmark.current()
        assert.is_table(current)
        assert.is_true(vim.tbl_contains(current, "at-current"))
      end)
    )

    it(
      "returns empty when no bookmarks at current change",
      in_prepared_jj_repo(function()
        -- Create bookmark then move away
        jj_harness.create_bookmark("elsewhere")
        jj_harness.new_change()

        local current = jj_bookmark.current()
        assert.is_table(current)
        eq(0, #current)
      end)
    )
  end)

  describe("bookmark behavior", function()
    it(
      "bookmarks do not auto-advance with new changes",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.create_bookmark("static")
        local change_id_at_bookmark = jj_harness.get_current_change_id()

        jj_harness.modify_file(root_dir .. "/file.txt", "content")
        jj_harness.describe_change("New change")
        jj_harness.new_change()

        -- Bookmark should still point to original change
        local bookmarks = jj_bookmark.get_bookmark_info()
        local static = nil
        for _, b in ipairs(bookmarks) do
          if b.name == "static" then
            static = b
            break
          end
        end
        assert.is_not_nil(static, "should find static bookmark")
        -- The change_id from the harness is full length, bookmark list shows short
        -- so we compare by prefix
        assert.is_true(
          change_id_at_bookmark:sub(1, #static.change_id) == static.change_id
            or static.change_id:sub(1, 8) == change_id_at_bookmark:sub(1, 8),
          "bookmark should still point to original change"
        )
      end)
    )
  end)
end)
