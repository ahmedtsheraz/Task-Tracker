require 'test_helper'

class FlashMessagesTest < ActionDispatch::IntegrationTest
  test "layout shows the alert after redirecting a signed-out visitor" do
    get tasks_url
    follow_redirect!

    assert_select "div.alert-danger", text: /You need to sign in or sign up/
  end

  test "layout shows the notice after deleting an account" do
    sign_in users(:ahmed)

    delete user_url(users(:ahmed))
    follow_redirect!

    assert_select "div.alert-success", text: /Your account has been deleted/
  end
end
