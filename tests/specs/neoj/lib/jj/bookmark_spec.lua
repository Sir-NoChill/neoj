local eq = assert.are.same
local jj_bookmark = require("neoj.lib.jj.bookmark")
local jj_harness = require("tests.util.jj_harness")
local in_prepared_jj_repo = jj_harness.in_prepared_jj_repo

describe("jj bookmark", function()
  -- NOTE: These tests are for Phase 3 (optional)
  -- Tests will fail until bookmark.lua TODOs are implemented

  describe("parse_bookmarks", function()
    it(
      "parses bookmark list output",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("main")
        jj_harness.create_bookmark("feature")

        local output = jj_harness.exec { "jj", "bookmark", "list" }

        -- TODO: Implement and uncomment
        -- local bookmarks = jj_bookmark.parse_bookmarks(output)

        -- assert.is_table(bookmarks)
        -- assert.is_true(#bookmarks >= 2)
      end)
    )

    it(
      "extracts bookmark name and target",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("test-bookmark")

        local output = jj_harness.exec { "jj", "bookmark", "list" }

        -- TODO: Implement and uncomment
        -- local bookmarks = jj_bookmark.parse_bookmarks(output)
        -- local bookmark = bookmarks[1]

        -- Expected format: "main: qpvuntsm 0568c538 Initial commit"
        -- assert.is_not_nil(bookmark.name)
        -- assert.is_not_nil(bookmark.change_id)
        -- assert.is_not_nil(bookmark.commit_id)
      end)
    )

    it(
      "handles bookmarks with no description",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("no-desc")

        local output = jj_harness.exec { "jj", "bookmark", "list" }

        -- TODO: Implement and uncomment
        -- local bookmarks = jj_bookmark.parse_bookmarks(output)
        -- Should handle gracefully
        -- assert.is_not_nil(bookmarks)
      end)
    )

    it(
      "handles empty bookmark list",
      in_prepared_jj_repo(function()
        -- No bookmarks created
        local output = jj_harness.exec { "jj", "bookmark", "list" }

        -- TODO: Implement and uncomment
        -- local bookmarks = jj_bookmark.parse_bookmarks(output)
        -- assert.is_table(bookmarks)
        -- assert.equals(0, #bookmarks)
      end)
    )
  end)

  describe("get_local_bookmarks", function()
    it(
      "returns local bookmarks only",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("local-branch")

        -- TODO: Implement and uncomment
        -- local bookmarks = jj_bookmark.get_local_bookmarks()

        -- assert.is_table(bookmarks)
        -- assert.is_true(#bookmarks > 0)
      end)
    )

    it(
      "filters out remote bookmarks",
      in_prepared_jj_repo(function()
        -- TODO: This test requires git remote setup
        -- If remote bookmarks exist (like "origin/main"), they should be filtered
        -- local bookmarks = jj_bookmark.get_local_bookmarks()
        -- for _, bookmark in ipairs(bookmarks) do
        --   assert.is_false(bookmark.name:match("origin/"))
        -- end
      end)
    )
  end)

  describe("get_all_bookmarks", function()
    it(
      "returns both local and remote bookmarks",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("local")

        -- TODO: Implement and uncomment
        -- local bookmarks = jj_bookmark.get_all_bookmarks()
        -- assert.is_table(bookmarks)
      end)
    )
  end)

  describe("create", function()
    it(
      "creates bookmark at current change",
      in_prepared_jj_repo(function()
        -- TODO: Implement and uncomment
        -- jj_bookmark.create("new-bookmark")

        -- local bookmarks = jj_harness.get_bookmarks()
        -- assert.is_true(vim.tbl_contains(bookmarks, "new-bookmark"))
      end)
    )

    it(
      "creates bookmark at specific revision",
      in_prepared_jj_repo(function()
        jj_harness.modify_file("file.txt", "content")
        jj_harness.describe_change("First")
        jj_harness.new_change()

        -- TODO: Implement and uncomment
        -- jj_bookmark.create("at-previous", "@-")

        -- Should create bookmark at parent change
        -- local bookmarks = jj_harness.get_bookmarks()
        -- assert.is_true(vim.tbl_contains(bookmarks, "at-previous"))
      end)
    )
  end)

  describe("delete", function()
    it(
      "deletes existing bookmark",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("to-delete")

        -- TODO: Implement and uncomment
        -- jj_bookmark.delete("to-delete")

        -- local bookmarks = jj_harness.get_bookmarks()
        -- assert.is_false(vim.tbl_contains(bookmarks, "to-delete"))
      end)
    )

    it(
      "handles non-existent bookmark gracefully",
      in_prepared_jj_repo(function()
        -- TODO: Implement and uncomment
        -- Should not error when deleting non-existent bookmark
        -- jj_bookmark.delete("does-not-exist")
      end)
    )
  end)

  describe("move", function()
    it(
      "moves bookmark to different revision",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("movable")
        jj_harness.modify_file("file.txt", "content")
        jj_harness.describe_change("New change")
        jj_harness.new_change()

        -- TODO: Implement and uncomment
        -- jj_bookmark.move("movable", "@-")

        -- Bookmark should now point to parent change
      end)
    )

    it(
      "moves bookmark to current change",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("here")
        jj_harness.new_change()

        -- TODO: Implement and uncomment
        -- jj_bookmark.move("here", "@")

        -- Bookmark should now point to current change
      end)
    )
  end)

  describe("rename", function()
    it(
      "renames existing bookmark",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("old-name")

        -- TODO: Implement and uncomment
        -- jj_bookmark.rename("old-name", "new-name")

        -- local bookmarks = jj_harness.get_bookmarks()
        -- assert.is_false(vim.tbl_contains(bookmarks, "old-name"))
        -- assert.is_true(vim.tbl_contains(bookmarks, "new-name"))
      end)
    )
  end)

  describe("exists", function()
    it(
      "returns true for existing bookmark",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("exists")

        -- TODO: Implement and uncomment
        -- local result = jj_bookmark.exists("exists")
        -- assert.is_true(result)
      end)
    )

    it(
      "returns false for non-existent bookmark",
      in_prepared_jj_repo(function()
        -- TODO: Implement and uncomment
        -- local result = jj_bookmark.exists("does-not-exist")
        -- assert.is_false(result)
      end)
    )
  end)

  describe("is_tracking", function()
    it(
      "checks if bookmark tracks remote",
      in_prepared_jj_repo(function()
        -- TODO: Implement and uncomment
        -- This requires git remote setup
        -- jj_bookmark.is_tracking("main")
      end)
    )
  end)

  describe("get_tracking_remote", function()
    it(
      "returns tracking remote for bookmark",
      in_prepared_jj_repo(function()
        -- TODO: Implement and uncomment
        -- This requires git remote setup
        -- local remote = jj_bookmark.get_tracking_remote("main")
      end)
    )
  end)

  describe("bookmark behavior differences from git", function()
    it(
      "bookmarks do not auto-advance with new changes",
      in_prepared_jj_repo(function()
        jj_harness.create_bookmark("static")
        local change_id_at_bookmark = jj_harness.get_current_change_id()

        jj_harness.modify_file("file.txt", "content")
        jj_harness.describe_change("New change")
        jj_harness.new_change()

        -- TODO: Implement and uncomment
        -- Bookmark should still point to original change, not current
        -- This is a key difference from git branches
        -- local bookmarks = jj_bookmark.get_all_bookmarks()
        -- local static = vim.tbl_filter(function(b) return b.name == "static" end, bookmarks)[1]
        -- assert.equals(change_id_at_bookmark, static.change_id)
      end)
    )
  end)

  describe("integration with git remotes", function()
    it(
      "handles git remote bookmarks",
      in_prepared_jj_repo(function()
        -- TODO: Implement and uncomment
        -- This requires git remote setup via jj git-remote add
        -- Test that bookmarks like "origin/main" are parsed correctly
      end)
    )
  end)
end)
