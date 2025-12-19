local eq = assert.are.same
local jj_repo = require("neoj.lib.jj.repository")
local jj_harness = require("tests.util.jj_harness")
local in_prepared_jj_repo = jj_harness.in_prepared_jj_repo

describe("jj repository", function()
  describe("instance", function()
    it(
      "returns singleton repository instance",
      in_prepared_jj_repo(function(root_dir)
        local repo1 = jj_repo.instance(root_dir)
        local repo2 = jj_repo.instance(root_dir)

        assert.is_not_nil(repo1)
        assert.is_not_nil(repo2)
        eq(repo1.workspace_root, repo2.workspace_root)
      end)
    )

    it(
      "resolves subdirectories to workspace root",
      in_prepared_jj_repo(function(root_dir)
        -- Create a subdirectory
        vim.fn.mkdir(root_dir .. "/subdir", "p")

        local repo1 = jj_repo.instance(root_dir)
        local repo2 = jj_repo.instance(root_dir .. "/subdir")

        assert.is_not_nil(repo1)
        assert.is_not_nil(repo2)
        eq(repo1.workspace_root, repo2.workspace_root)
      end)
    )
  end)

  describe("create", function()
    it(
      "initializes repository state",
      in_prepared_jj_repo(function(root_dir)
        jj_repo.reset() -- clear cache
        local repo = jj_repo.create(root_dir)

        assert.is_not_nil(repo)
        eq(root_dir, repo.workspace_root)
        eq(root_dir .. "/.jj", repo.jj_dir)
      end)
    )

    it(
      "has correct state structure",
      in_prepared_jj_repo(function(root_dir)
        jj_repo.reset()
        local repo = jj_repo.create(root_dir)

        assert.is_not_nil(repo.current)
        assert.is_not_nil(repo.bookmarks)
        assert.is_not_nil(repo.working_copy)
        assert.is_not_nil(repo.untracked)
        assert.is_not_nil(repo.recent)
        assert.is_table(repo.working_copy.items)
        assert.is_table(repo.untracked.items)
      end)
    )

    it(
      "returns nil for non-jj directory",
      function()
        local temp_dir = require("tests.util.util").create_temp_dir("not-jj")
        vim.api.nvim_set_current_dir(temp_dir)

        jj_repo.reset()
        local repo = jj_repo.create(temp_dir)
        assert.is_nil(repo)
      end
    )
  end)

  describe("refresh", function()
    it(
      "populates current change info",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.describe_change("My test change")

        jj_repo.reset()
        local repo = jj_repo.instance(root_dir)
        repo:refresh()

        assert.is_not_nil(repo.current, "repo.current should exist")
        assert.is_not_nil(repo.current.change_id, "change_id should be populated")
        assert.is_not_nil(repo.current.commit_id, "commit_id should be populated")
        eq("My test change", repo.current.description)
      end)
    )

    it(
      "updates state when description changes",
      in_prepared_jj_repo(function(root_dir)
        jj_repo.reset()
        local repo = jj_repo.instance(root_dir)

        jj_harness.describe_change("First description")
        repo:refresh()
        local first_change_id = repo.current.change_id
        assert.is_not_nil(first_change_id, "change_id should exist after refresh")
        eq("First description", repo.current.description)

        jj_harness.describe_change("Second description")
        repo:refresh()

        eq(first_change_id, repo.current.change_id, "change_id should not change")
        eq("Second description", repo.current.description)
      end)
    )

    it(
      "handles errors gracefully",
      in_prepared_jj_repo(function(root_dir)
        local repo = jj_repo.instance(root_dir)

        assert.has_no.errors(function()
          repo:refresh()
          repo:refresh()
        end)

        assert.is_not_nil(repo.current.change_id)
      end)
    )

    it(
      "populates working_copy items after file modification",
      in_prepared_jj_repo(function(root_dir)
        local repo = jj_repo.instance(root_dir)
        repo:refresh()
        eq(0, #repo.working_copy.items, "fresh change should have no items")

        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")
        repo:refresh()

        assert.is_true(#repo.working_copy.items > 0, "should have working copy items after modification")
      end)
    )

    it(
      "populates multiple working_copy items",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")
        jj_harness.write_file(root_dir .. "/new.lua", "-- new")
        jj_harness.delete_file(root_dir .. "/module.lua")

        local repo = jj_repo.instance(root_dir)
        repo:refresh()

        eq(3, #repo.working_copy.items, "should have 3 working copy items")
      end)
    )

    it(
      "populates recent changes after refresh",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.describe_change("Test change")
        jj_harness.new_change()
        jj_harness.describe_change("Second change")

        jj_repo.reset()
        local repo = jj_repo.instance(root_dir)
        repo:refresh()

        assert.is_not_nil(repo.recent.items)
        assert.is_true(#repo.recent.items > 0, "should have recent items")

        local found_current = false
        for _, item in ipairs(repo.recent.items) do
          if item.is_current then
            found_current = true
            break
          end
        end
        assert.is_true(found_current, "should mark current change")
      end)
    )
  end)

  describe("reset", function()
    it(
      "clears instance cache",
      in_prepared_jj_repo(function(root_dir)
        local repo1 = jj_repo.instance(root_dir)
        assert.is_not_nil(repo1)

        jj_repo.reset()

        -- After reset, creating a new instance should work
        local repo2 = jj_repo.instance(root_dir)
        assert.is_not_nil(repo2)
      end)
    )
  end)

  describe("state structure", function()
    it(
      "has no staged section (unlike git)",
      in_prepared_jj_repo(function(root_dir)
        local repo = jj_repo.instance(root_dir)

        -- JJ has no staging area
        assert.is_nil(repo.staged)
        assert.is_not_nil(repo.working_copy)
      end)
    )
  end)
end)
