require 'test_helper'

class TasksControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:ahmed)
  end

  test "should get index" do
    get tasks_url
    assert_response :success
  end

  test "should show task" do
    get task_url(tasks(:rails_task))
    assert_response :success
  end

  test "should get new" do
    get new_task_url
    assert_response :success
  end

  test "should create task" do
    assert_difference "Task.count", 1 do
      post tasks_url, params: {
        task: {
          title: "New test task",
          description: "Created through request test",
          status: "pending",
          due_date: "2026-12-01"
        }
      }
    end

    assert_redirected_to task_url(Task.last)
  end

  test "should get edit" do
    get edit_task_url(tasks(:rails_task))
    assert_response :success
  end

  test "should update task" do
    patch task_url(tasks(:rails_task)), params: {
      task: { title: "Updated task title" }
    }

    assert_redirected_to task_url(tasks(:rails_task))
    assert_equal "Updated task title", tasks(:rails_task).reload.title
  end

  test "should destroy task" do
    assert_difference "Task.count", -1 do
      delete task_url(tasks(:rails_task))
    end

    assert_redirected_to tasks_url
  end

  test "should assign task to current user" do
    assert_difference "Task.count", 1 do
      post tasks_url, params: {
        task: {
          title: "Ahmed's new task",
          description: "Testing current user assignment",
          status: "pending",
          due_date: "2026-12-01"
        }
      }
    end

    assert_equal users(:ahmed), Task.last.user
  end

  # --- shared error messages partial (task form) ---

  test "failed create re-renders the new form with the shared error box" do
    assert_no_difference "Task.count" do
      post tasks_url, params: { task: { title: "", status: "pending" } }
    end

    assert_response :unprocessable_entity
    assert_select "div.alert-danger" do
      assert_select "h6", text: /1 error\s+prevented this task from being saved/
      assert_select "li", text: "Title can't be blank"
    end
    assert_select "form[action=?]", tasks_path
  end

  test "failed update re-renders the edit form with the shared error box" do
    task = tasks(:rails_task)

    patch task_url(task), params: { task: { title: "", status: "bogus" } }

    assert_response :unprocessable_entity
    assert_equal "Learn Rails testing", task.reload.title
    assert_select "div.alert-danger" do
      assert_select "h6", text: /2 errors\s+prevented this task from being saved/
      assert_select "li", text: "Title can't be blank"
      assert_select "li", count: 2
    end
  end

  test "new task form shows no error box before submitting" do
    get new_task_url

    assert_select "div.alert-danger", count: 0
  end
end
