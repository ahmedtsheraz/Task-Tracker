require 'test_helper'

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:ahmed)
  end

  test "should show user's tasks" do
    get tasks_user_url(users(:ahmed))

    assert_response :success
    assert_select "h2", "My Tasks"
    assert_select "td", text: tasks(:rails_task).title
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

  # --- shared error messages partial (user form) ---

  test "edit profile form shows no error box before submitting" do
    get edit_user_url(users(:ahmed))

    assert_response :success
    assert_select "form[action=?]", user_path(users(:ahmed))
    assert_select "div.alert-danger", count: 0
  end

  test "failed profile update re-renders the form with the shared error box" do
    user = users(:ahmed)

    patch user_url(user), params: { user: { name: "", email: user.email } }

    assert_response :unprocessable_entity
    assert_equal "ahmed sheraz", user.reload.name
    assert_select "div.alert-danger[role=alert]" do
      assert_select "h6", text: /1 error\s+prevented this user from being saved/
      assert_select "li", text: "Name can't be blank"
    end
    assert_select "input[name=?]", "user[name]"
  end

  test "successful profile update saves and normalizes the name" do
    user = users(:ahmed)

    patch user_url(user), params: { user: { name: "new name", email: user.email } }

    assert_redirected_to user_url(user)
    assert_equal "New Name", user.reload.name
  end
end
