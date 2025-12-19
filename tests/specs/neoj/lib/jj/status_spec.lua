local eq = assert.are.same
local jj_status = require("neoj.lib.jj.status")
local jj_harness = require("tests.util.jj_harness")
local in_prepared_jj_repo = jj_harness.in_prepared_jj_repo
local ItemFilter = require("neoj.lib.item_filter")

describe("jj status", function()
  describe("current_change", function()
    it(
      "returns current change information",
      in_prepared_jj_repo(function()
        jj_harness.describe_change("Test change description")

        local change = jj_status.current_change()

        assert.is_not_nil(change, "change should not be nil")
        assert.is_not_nil(change.change_id, "change_id should exist")
        assert.is_not_nil(change.commit_id, "commit_id should exist")
        eq(change.description, "Test change description")
      end)
    )

    it(
      "handles changes with no description",
      in_prepared_jj_repo(function()
        local change = jj_status.current_change()

        assert.is_not_nil(change, "change should not be nil")
        assert.is_not_nil(change.change_id, "change_id should exist")
        assert.is_not_nil(change.commit_id, "commit_id should exist")
        assert.is_not_nil(change.description, "description should exist")
      end)
    )

    it(
      "returns different change_id and commit_id",
      in_prepared_jj_repo(function()
        local change = jj_status.current_change()

        assert.is_not_nil(change, "change should not be nil")
        assert.is_not.equal(change.change_id, change.commit_id, "IDs should be different")
        assert.is_true(#change.change_id >= 8, "change_id should be at least 8 chars")
        assert.is_true(#change.commit_id >= 8, "commit_id should be at least 8 chars")
      end)
    )

    it(
      "trims whitespace from parsed values",
      in_prepared_jj_repo(function()
        jj_harness.describe_change("Clean description")

        local change = jj_status.current_change()

        assert.is_false(change.change_id:match("^%s") ~= nil, "change_id should not start with whitespace")
        assert.is_false(change.change_id:match("%s$") ~= nil, "change_id should not end with whitespace")
        assert.is_false(change.commit_id:match("^%s") ~= nil, "commit_id should not start with whitespace")
        assert.is_false(change.commit_id:match("%s$") ~= nil, "commit_id should not end with whitespace")
      end)
    )

    it(
      "includes is_empty and has_conflicts fields",
      in_prepared_jj_repo(function()
        local change = jj_status.current_change()

        assert.is_not_nil(change.is_empty, "is_empty field should exist")
        assert.is_not_nil(change.has_conflicts, "has_conflicts field should exist")
        assert.is_boolean(change.is_empty, "is_empty should be boolean")
        assert.is_boolean(change.has_conflicts, "has_conflicts should be boolean")
      end)
    )

    it(
      "reports is_empty=true when no files are modified",
      in_prepared_jj_repo(function()
        -- Fresh change after jj new, no modifications
        local change = jj_status.current_change()
        assert.is_true(change.is_empty, "fresh change should be empty")
      end)
    )

    it(
      "reports is_empty=false when files are modified",
      in_prepared_jj_repo(function(root_dir)
        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified content")

        local change = jj_status.current_change()
        assert.is_false(change.is_empty, "change with modifications should not be empty")
      end)
    )
  end)

  describe("update_status", function()
    it(
      "parses modified files",
      in_prepared_jj_repo(function(root_dir)
        local state = {
          workspace_root = root_dir,
          working_copy = { items = {} },
          untracked = { items = {} },
        }

        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified content")

        -- Register and call update_status
        local meta = {}
        jj_status.register(meta)
        meta.update_status(state)

        assert.is_true(#state.working_copy.items >= 1, "should have working copy items")
        local found = false
        for _, item in ipairs(state.working_copy.items) do
          if item.name == "init.lua" and item.mode == "M" then
            found = true
            break
          end
        end
        assert.is_true(found, "should find modified init.lua")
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

        jj_harness.write_file(root_dir .. "/new.lua", "-- new file")

        local meta = {}
        jj_status.register(meta)
        meta.update_status(state)

        local found = false
        for _, item in ipairs(state.working_copy.items) do
          if item.name == "new.lua" and item.mode == "A" then
            found = true
            break
          end
        end
        assert.is_true(found, "should find added new.lua")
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

        jj_harness.delete_file(root_dir .. "/module.lua")

        local meta = {}
        jj_status.register(meta)
        meta.update_status(state)

        local found = false
        for _, item in ipairs(state.working_copy.items) do
          if item.name == "module.lua" and item.mode == "D" then
            found = true
            break
          end
        end
        assert.is_true(found, "should find deleted module.lua")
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

        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")
        jj_harness.write_file(root_dir .. "/new.lua", "-- new")
        jj_harness.delete_file(root_dir .. "/module.lua")

        local meta = {}
        jj_status.register(meta)
        meta.update_status(state)

        assert.equals(3, #state.working_copy.items, "should have 3 working copy items")
      end)
    )

    it(
      "creates StatusItems with correct fields",
      in_prepared_jj_repo(function(root_dir)
        local state = {
          workspace_root = root_dir,
          working_copy = { items = {} },
          untracked = { items = {} },
        }

        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")

        local meta = {}
        jj_status.register(meta)
        meta.update_status(state)

        assert.is_true(#state.working_copy.items >= 1)
        local item = state.working_copy.items[1]
        assert.is_not_nil(item.name, "item should have name")
        assert.is_not_nil(item.mode, "item should have mode")
        assert.is_not_nil(item.absolute_path, "item should have absolute_path")
        assert.is_not_nil(item.escaped_path, "item should have escaped_path")
      end)
    )

    it(
      "resets items on each call",
      in_prepared_jj_repo(function(root_dir)
        local state = {
          workspace_root = root_dir,
          working_copy = { items = {} },
          untracked = { items = {} },
        }

        jj_harness.modify_file(root_dir .. "/init.lua", "-- modified")

        local meta = {}
        jj_status.register(meta)

        -- Call twice
        meta.update_status(state)
        local count1 = #state.working_copy.items

        meta.update_status(state)
        local count2 = #state.working_copy.items

        assert.equals(count1, count2, "item count should be same after re-parse")
      end)
    )
  end)
end)
