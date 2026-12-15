require 'test_helper'

class TasksHelperTest < ActionView::TestCase
  test "formats a due date as day, short month and year" do
    task = Task.new(due_date: Date.new(2026, 11, 4), status: "pending")

    travel_to Date.new(2026, 11, 1) do
      assert_equal "4 Nov 2026", due_date_label(task)
    end
  end

  test "marks an overdue date in red with a tooltip" do
    task = Task.new(due_date: Date.new(2026, 11, 4), status: "pending")

    travel_to Date.new(2026, 12, 15) do
      html = Nokogiri::HTML.fragment(due_date_label(task))
      span = html.at_css("span.text-danger.font-weight-bold")

      assert_equal "4 Nov 2026", span.text
      assert_equal "Overdue", span["title"]
    end
  end

  test "does not mark a completed task as overdue" do
    task = Task.new(due_date: Date.new(2026, 11, 4), status: "completed")

    travel_to Date.new(2026, 12, 15) do
      assert_equal "4 Nov 2026", due_date_label(task)
    end
  end

  test "shows a muted Not set without a due date" do
    html = Nokogiri::HTML.fragment(due_date_label(Task.new(due_date: nil)))

    assert_equal "Not set", html.at_css("span.text-muted").text
  end

  test "owner label shows the first initial in a circle and the full name" do
    html = Nokogiri::HTML.fragment(owner_label(User.new(name: "ahmed sheraz")))

    assert_equal "A", html.at_css("span.avatar-sm").text
    assert_equal "Aahmed sheraz", html.text
  end

  test "owner label escapes the name" do
    html = owner_label(User.new(name: "<b>x</b>"))

    assert_includes html, "&lt;b&gt;x&lt;/b&gt;"
  end
end
