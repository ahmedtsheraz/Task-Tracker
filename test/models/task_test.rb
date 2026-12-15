require 'test_helper'

class TaskTest < ActiveSupport::TestCase
  test "should not save task without a title" do
    task = Task.new(status: "pending", user: users(:ahmed))

    assert_not task.save
  end

  test "should require a valid status" do
    task = Task.new(
      title: "Test Task",
      status: "invalid",
      user: users(:ahmed)
    )

    assert_not task.save
  end

  test "should save task with valid attributes" do
    task = Task.new(
      title: "New Task",
      description: "Testing task creation",
      status: "pending",
      user: users(:ahmed)
    )

    assert task.save
  end

  test "should belong to a user" do
    assert_equal users(:ahmed), tasks(:rails_task).user
  end

  test "should have many comments" do
    assert_equal 2, tasks(:rails_task).comments.count
  end

  test "should destroy associated comments when destroyed" do
    task = tasks(:rails_task)

    assert_difference "Comment.count", -2 do
      task.destroy
    end
  end

  test "defines the allowed statuses once" do
    assert_equal %w[pending in_progress completed], Task::STATUSES
  end

  test "accepts every defined status" do
    Task::STATUSES.each do |status|
      task = Task.new(title: "Task", status: status, user: users(:ahmed))

      assert task.valid?, "#{status} should be valid"
    end
  end

  test "search matches part of a title, ignoring case" do
    assert_equal [tasks(:rails_task)], Task.search("rails TEST").to_a
    assert_equal [tasks(:blog_task)], Task.search("blog").to_a
  end

  test "search returns every task for a blank query" do
    assert_equal Task.count, Task.search("").count
    assert_equal Task.count, Task.search(nil).count
    assert_equal Task.count, Task.search("   ").count
  end

  test "search treats percent and underscore literally" do
    assert_empty Task.search("%")
    assert_empty Task.search("_")
  end

  test "with_status keeps only tasks with that status" do
    assert_equal [tasks(:rails_task)], Task.with_status("in_progress").to_a
    assert_equal [tasks(:blog_task)], Task.with_status("pending").to_a
  end

  test "with_status ignores a blank or unknown status" do
    assert_equal Task.count, Task.with_status("").count
    assert_equal Task.count, Task.with_status(nil).count
    assert_equal Task.count, Task.with_status("bogus").count
  end

  test "search and status filter can be combined" do
    assert_equal [tasks(:rails_task)], Task.search("rails").with_status("in_progress").to_a
    assert_empty Task.search("rails").with_status("pending")
  end

  test "a past due date on an unfinished task is overdue" do
    travel_to Date.new(2026, 12, 15) do
      assert Task.new(due_date: Date.new(2026, 12, 14), status: "pending").overdue?
      assert Task.new(due_date: Date.new(2026, 11, 1), status: "in_progress").overdue?
    end
  end

  test "a completed task is never overdue" do
    travel_to Date.new(2026, 12, 15) do
      assert_not Task.new(due_date: Date.new(2026, 11, 1), status: "completed").overdue?
    end
  end

  test "a task due today or later is not overdue" do
    travel_to Date.new(2026, 12, 15) do
      assert_not Task.new(due_date: Date.new(2026, 12, 15), status: "pending").overdue?
      assert_not Task.new(due_date: Date.new(2026, 12, 16), status: "pending").overdue?
    end
  end

  test "a task without a due date is not overdue" do
    assert_not Task.new(due_date: nil, status: "pending").overdue?
  end
end
