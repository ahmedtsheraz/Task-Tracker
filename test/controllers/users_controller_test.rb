require 'test_helper'

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:ahmed)
  end

  test "should show user's tasks" do
    get tasks_user_url(users(:ahmed))

    assert_response :success
    assert_select "h2", "My Tasks"
    assert_select "td a", text: tasks(:rails_task).title
  end

  test "should show empty message when user has no tasks" do
    user = User.create!(
      name: "New User",
      email: "newuser@example.com",
      password: "123456",
      password_confirmation: "123456"
    )

    sign_in user

    get tasks_user_url(user)

    assert_response :success
    assert_select "h5", "You don't have any tasks yet."
  end

  # --- _task partial reused with owner actions (My Tasks) ---

  test "my tasks renders only the current user's tasks as rows" do
    get tasks_user_url(users(:ahmed))

    assert_select "tbody tr", count: users(:ahmed).tasks.count
    assert_select "tbody td a", text: tasks(:rails_task).title
    assert_select "tbody td a", text: tasks(:blog_task).title, count: 0
  end

  test "my tasks rows link the title and include edit and delete actions" do
    task = tasks(:rails_task)

    get tasks_user_url(users(:ahmed))

    assert_select "tbody a[href=?]", task_path(task), text: task.title
    assert_select "tbody a[href=?]", edit_task_path(task), text: "Edit"
    assert_select "tbody a[href=?][data-method=delete][data-confirm]",
                  task_path(task), text: "Delete"
  end

  test "my tasks rows use the shared status badge" do
    get tasks_user_url(users(:ahmed))

    assert_select "tbody span.badge.badge-primary.p-2", text: "In progress"
  end

  test "my tasks shows Not set for a missing due date" do
    users(:ahmed).tasks.create!(title: "Undated", status: "pending", due_date: nil)

    get tasks_user_url(users(:ahmed))

    assert_select "tbody td", text: "Not set", count: 1
  end

  test "my tasks keeps its own empty state instead of an empty table" do
    user = User.create!(
      name: "Fresh User",
      email: "fresh@example.com",
      password: "123456",
      password_confirmation: "123456"
    )
    sign_in user

    get tasks_user_url(user)

    assert_select "table", count: 0
    assert_select "a[href=?]", new_task_path, text: "Create New Task"
  end

  test "my tasks has no separate show button" do
    get tasks_user_url(users(:ahmed))

    assert_select "tbody a", text: "Show", count: 0
    assert_select "thead th", text: "Actions", count: 1
  end

  test "my tasks shows overdue dates in red" do
    travel_to Date.new(2026, 12, 15) do
      get tasks_user_url(users(:ahmed))
    end

    assert_select "tbody td span.text-danger", text: "20 Nov 2026"
  end

  test "my tasks has no owner column" do
    get tasks_user_url(users(:ahmed))

    assert_select "thead th", text: "Owner", count: 0
    assert_select "span.avatar-sm", count: 0
  end

  test "my tasks shows the description preview" do
    get tasks_user_url(users(:ahmed))

    assert_select "tbody td small.text-muted", text: tasks(:rails_task).description
  end
end
