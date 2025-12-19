local eq = assert.are.same
local jj_repo = require("neoj.lib.jj.repository")
local jj_harness = require("tests.util.jj_harness")
local in_prepared_jj_repo = jj_harness.in_prepared_jj_repo

describe("jj repository", function()
  -- NOTE: These tests will fail until repository.lua TODOs are implemented
  -- They serve as TDD specifications

  describe("instance", function()
    it(
      "returns singleton repository instance",
      in_prepared_jj_repo(function()
        local repo1 = jj_repo.instance()
        local repo2 = jj_repo.instance()

        assert.is_not_nil(repo1)
        assert.equals(repo1, repo2) -- Same instance
      end)
    )
  end)

  describe("create", function()
    it(
      "initializes repository state",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)

        -- assert.is_not_nil(repo)
        -- assert.equals(root_dir, repo.workspace_root)
        -- assert.equals(root_dir .. "/.jj", repo.jj_dir)
        -- assert.is_table(repo.head)
        -- assert.is_table(repo.working_copy)
        -- assert.is_table(repo.untracked)
        -- assert.is_table(repo.recent)
      end)
    )

    it(
      "populates head with current change info",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.describe_change("Test change")

        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)

        -- assert.is_not_nil(repo.head.change_id)
        -- assert.is_not_nil(repo.head.commit_id)
        -- assert.equals("Test change", repo.head.description)
      end)
    )
  end)

  describe("refresh", function()
    it(
      "updates repository state",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)
        -- local old_change_id = repo.head.change_id

        -- jj_harness.new_change()
        -- repo.refresh()

        -- local new_change_id = repo.head.change_id
        -- assert.is_not.equal(old_change_id, new_change_id)
      end)
    )

    it(
      "updates working_copy items after file modification",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)
        -- eq(0, #repo.working_copy.items)

        -- jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")
        -- repo.refresh()

        -- assert.is_true(#repo.working_copy.items > 0)
      end)
    )

    it(
      "updates recent changes",
      in_prepared_jj_repo(function(root_dir)
        -- Create several changes
        for i = 1, 3 do
          jj_harness.write_file(root_dir .. "/file" .. i .. ".txt", "content")
          jj_harness.describe_change("Change " .. i)
          jj_harness.new_change()
        end

        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)
        -- repo.refresh()

        -- assert.is_not_nil(repo.recent.items)
        -- assert.is_true(#repo.recent.items > 0)
      end)
    )

    it(
      "respects item filter during refresh",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- a")
        jj_harness.modify_file(root_dir .. "/README.md", "# b")

        -- TODO: Implement and uncomment
        -- Create filter that only matches .lua files
        -- local filter = require("neoj.lib.item_filter").create()
        -- filter:set_filter("*.lua")

        -- local repo = jj_repo.create(root_dir)
        -- repo.refresh(filter)

        -- Verify only init.lua is included
        -- assert.is_true(#repo.working_copy.items == 1)
        -- assert.equals("init.lua", repo.working_copy.items[1].name)
      end)
    )
  end)

  describe("reset", function()
    it(
      "clears repository state",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)
        -- jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")
        -- repo.refresh()

        -- assert.is_true(#repo.working_copy.items > 0)

        -- repo.reset()

        -- assert.equals(0, #repo.working_copy.items)
        -- assert.is_nil(repo.head.change_id)
      end)
    )
  end)

  describe("state structure", function()
    it(
      "has no staged section (unlike git)",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)

        -- JJ has no staging area
        -- assert.is_nil(repo.staged)
        -- assert.is_not_nil(repo.working_copy)
      end)
    )

    it(
      "working_copy contains all tracked changes",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- a")
        jj_harness.write_file(root_dir .. "/new.lua", "-- b")
        jj_harness.delete_file(root_dir .. "/module.lua")

        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)
        -- repo.refresh()

        -- All changes should be in working_copy
        -- assert.equals(3, #repo.working_copy.items)
      end)
    )

    it(
      "untracked contains files not in change",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Determine how JJ handles untracked files
        -- In JJ, new files are automatically tracked
        -- True "untracked" may be files you haven't touched or explicitly ignored
      end)
    )
  end)

  describe("integration with status", function()
    it(
      "delegates status parsing to jj.status module",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)

        -- Verify that refresh() calls require("neoj.lib.jj.status").update_status()
        -- This ensures separation of concerns
      end)
    )
  end)

  describe("integration with log", function()
    it(
      "delegates recent changes to jj.log module",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)

        -- Verify that refresh() calls require("neoj.lib.jj.log").recent()
        -- to populate repo.recent.items
      end)
    )
  end)

  describe("change_id vs commit_id", function()
    it(
      "stores both change_id and commit_id in head",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)

        -- assert.is_not_nil(repo.head.change_id)
        -- assert.is_not_nil(repo.head.commit_id)
        -- assert.is_not.equal(repo.head.change_id, repo.head.commit_id)
      end)
    )

    it(
      "change_id persists across description changes",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Implement and uncomment
        -- local repo = jj_repo.create(root_dir)
        -- local original_change_id = repo.head.change_id
        -- local original_commit_id = repo.head.commit_id

        -- jj_harness.describe_change("New description")
        -- repo.refresh()

        -- Change ID should persist, but commit ID changes
        -- assert.equals(original_change_id, repo.head.change_id)
        -- assert.is_not.equal(original_commit_id, repo.head.commit_id)
      end)
    )
  end)

  describe("error handling", function()
    it(
      "handles non-jj directory gracefully",
      function()
        local temp_dir = require("tests.util.util").create_temp_dir("not-jj")
        vim.api.nvim_set_current_dir(temp_dir)

        -- TODO: Implement and uncomment
        -- Should either return nil or empty repo state
        -- local repo = jj_repo.create(temp_dir)
        -- assert.is_not_nil(repo) -- or assert.is_nil(repo)
      end
    )
  end)
end)
