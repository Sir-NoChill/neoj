local eq = assert.are.same
local jj_status = require("neoj.lib.jj.status")
local jj_harness = require("tests.util.jj_harness")
local in_prepared_jj_repo = jj_harness.in_prepared_jj_repo

describe("jj status", function()
  -- NOTE: These tests will fail until status.lua TODOs are implemented
  -- They serve as TDD specifications for the implementation

  describe("current_change", function()
    it(
      "returns current change information",
      in_prepared_jj_repo(function()
        jj_harness.describe_change("Test change description")

        local change = jj_status.current_change()

        assert.is_not_nil(change)
        assert.is_not_nil(change.change_id)
        assert.is_not_nil(change.commit_id)
        eq(change.description, "Test change description")
      end)
    )

    it(
      "handles changes with no description",
      in_prepared_jj_repo(function()
        -- Current change has default description from setup
        local change = jj_status.current_change()

        assert.is_not_nil(change)
        assert.is_not_nil(change.change_id)
        assert.is_not_nil(change.commit_id)
        -- Description should exist (may be empty or default)
        assert.is_not_nil(change.description)
      end)
    )

    it(
      "returns different change_id and commit_id",
      in_prepared_jj_repo(function()
        local change = jj_status.current_change()

        assert.is_not.equal(change.change_id, change.commit_id)
        -- Change IDs are typically 8 chars when shortened
        assert.is_true(#change.change_id >= 8)
        assert.is_true(#change.commit_id >= 8)
      end)
    )
  end)

  describe("update_status", function()
    -- These tests validate the TODO: update_status implementation

    it(
      "parses modified files",
      in_prepared_jj_repo(function(root_dir)
        -- Create a state structure
        local state = {
          workspace_root = root_dir,
          working_copy = { items = {} },
          untracked = { items = {} },
        }

        -- Modify a file
        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified content")

        -- TODO: This will fail until update_status is implemented
        -- jj_status.update_status(state, require("neoj.lib.item_filter").create())

        -- Expected assertions:
        -- assert.equals(1, #state.working_copy.items)
        -- assert.equals("M", state.working_copy.items[1].mode)
        -- assert.equals("init.lua", state.working_copy.items[1].name)
      end)
    )

    it(
      "parses added files",
      in_prepared_jj_repo(function(root_dir)
        local state = {
          workspace_root = root_dir,
          working_copy = { items = {} },
          untracked = { items = {} },
        }

        -- Add new file
        jj_harness.write_file(root_dir .. "/new.lua", "-- new file")

        -- TODO: Implement and uncomment
        -- jj_status.update_status(state, require("neoj.lib.item_filter").create())

        -- Expected: state.working_copy.items should contain new.lua with mode "A"
      end)
    )

    it(
      "parses deleted files",
      in_prepared_jj_repo(function(root_dir)
        local state = {
          workspace_root = root_dir,
          working_copy = { items = {} },
          untracked = { items = {} },
        }

        -- Delete a file
        jj_harness.delete_file(root_dir .. "/module.lua")

        -- TODO: Implement and uncomment
        -- jj_status.update_status(state, require("neoj.lib.item_filter").create())

        -- Expected: state.working_copy.items should contain module.lua with mode "D"
      end)
    )

    it(
      "parses untracked files",
      in_prepared_jj_repo(function(root_dir)
        local state = {
          workspace_root = root_dir,
          working_copy = { items = {} },
          untracked = { items = {} },
        }

        -- Untracked files don't exist in the change yet
        -- In jj, new files are automatically tracked, so true "untracked"
        -- are files you haven't touched yet or explicitly ignored

        -- TODO: Determine how jj handles untracked files
        -- This may differ from git behavior
      end)
    )

    it(
      "handles multiple file changes",
      in_prepared_jj_repo(function(root_dir)
        local state = {
          workspace_root = root_dir,
          working_copy = { items = {} },
          untracked = { items = {} },
        }

        -- Multiple operations
        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")
        jj_harness.write_file(root_dir .. "/new.lua", "-- new")
        jj_harness.delete_file(root_dir .. "/module.lua")

        -- TODO: Implement and uncomment
        -- jj_status.update_status(state, require("neoj.lib.item_filter").create())

        -- Expected: 3 items in working_copy
        -- assert.equals(3, #state.working_copy.items)
      end)
    )
  end)

  describe("update_file", function()
    -- Tests for the update_file helper function

    it(
      "creates StatusItem with correct fields",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: This tests internal function update_file
        -- Will need to be tested once implemented
        -- Should create item with: mode, name, absolute_path, escaped_path
      end)
    )

    it(
      "handles renamed files",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Test rename detection
        -- JJ shows renames as "R old → new"
        -- update_file should capture both old and new names
      end)
    )
  end)

  describe("item_collection", function()
    -- Tests for caching behavior

    it(
      "caches items for reuse",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Test that diffs are cached and reused
        -- This optimizes performance by not re-parsing diffs unnecessarily
      end)
    )

    it(
      "invalidates cache when filter matches",
      in_prepared_jj_repo(function(root_dir)
        -- TODO: Test that cached diffs are cleared when file changes
      end)
    )
  end)
end)
