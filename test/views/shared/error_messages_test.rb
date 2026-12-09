require 'test_helper'

class SharedErrorMessagesPartialTest < ActionView::TestCase
  def render_errors(object)
    render partial: "shared/error_messages", locals: { object: object }
    Nokogiri::HTML.fragment(rendered)
  end

  test "renders nothing when the object has no errors" do
    html = render_errors(tasks(:rails_task))

    assert_empty rendered.strip
    assert_nil html.at_css(".alert-danger")
  end

  test "renders nothing for a new object that has not been validated" do
    render_errors(Task.new)

    assert_empty rendered.strip
  end

  test "uses a singular heading for one error" do
    comment = Comment.new(task: tasks(:rails_task), user: users(:ahmed), body: "")
    comment.valid?

    html = render_errors(comment)

    assert_equal 1, comment.errors.count
    assert_match(/1 error\s+prevented this comment from being saved:/,
                 html.at_css("h6").text)
  end

  test "uses a plural heading for several errors" do
    task = Task.new(user: users(:ahmed), title: "", status: "bogus")
    task.valid?

    html = render_errors(task)

    assert_equal 2, task.errors.count
    assert_match(/2 errors\s+prevented this task from being saved:/,
                 html.at_css("h6").text)
  end

  test "lists every full error message" do
    task = Task.new(user: users(:ahmed), title: "", status: "bogus")
    task.valid?

    html = render_errors(task)
    items = html.css("li").map(&:text)

    assert_equal task.errors.full_messages, items
    assert_includes items, "Title can't be blank"
  end

  test "names the model in the heading" do
    user = User.new
    user.valid?

    html = render_errors(user)

    assert_match(/prevented this user from being saved:/, html.at_css("h6").text)
  end

  test "uses the bootstrap danger alert markup" do
    task = Task.new(user: users(:ahmed), title: "")
    task.valid?

    html = render_errors(task)

    assert html.at_css("div.alert.alert-danger[role=alert]")
    assert html.at_css("ul.mb-0.pl-3")
  end
end
