require 'test_helper'

class PageTitlesTest < ActionDispatch::IntegrationTest
  def assert_title(expected)
    assert_response :success
    assert_select "title", count: 1, text: expected
  end

  test "task pages have their own titles" do
    sign_in users(:ahmed)
    task = tasks(:rails_task)

    get tasks_url
    assert_title "All Tasks | TaskTracker"

    get task_url(task)
    assert_title "#{task.title} | TaskTracker"

    get new_task_url
    assert_title "New Task | TaskTracker"

    get edit_task_url(task)
    assert_title "Edit Task | TaskTracker"
  end

  test "comment edit page has its own title" do
    sign_in users(:ahmed)
    comment = comments(:first_comment)

    get edit_task_comment_url(comment.task, comment)
    assert_title "Edit Comment | TaskTracker"
  end

  test "user pages have their own titles" do
    user = users(:ahmed)
    sign_in user

    get user_url(user)
    assert_title "My Profile | TaskTracker"

    get edit_user_url(user)
    assert_title "Edit Profile | TaskTracker"

    get tasks_user_url(user)
    assert_title "My Tasks | TaskTracker"

    get edit_user_registration_url
    assert_title "Account Settings | TaskTracker"
  end

  test "signed-out pages have their own titles" do
    get new_user_session_url
    assert_title "Log In | TaskTracker"

    get new_user_registration_url
    assert_title "Sign Up | TaskTracker"

    get new_user_password_url
    assert_title "Forgot Password | TaskTracker"

    get edit_user_password_url(reset_password_token: "token")
    assert_title "Change Password | TaskTracker"
  end

  test "task title is escaped once in the page title" do
    sign_in users(:ahmed)
    task = users(:ahmed).tasks.create!(title: "Tom & <Jerry>", status: "pending")

    get task_url(task)

    assert_includes response.body,
                    "<title>Tom &amp; &lt;Jerry&gt; | TaskTracker</title>"
  end
end
