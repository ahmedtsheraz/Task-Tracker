require 'test_helper'

class FlashPartialTest < ActionView::TestCase
  def render_flash(messages = {})
    messages.each { |type, message| flash[type] = message }
    render partial: "layouts/flash"
    Nokogiri::HTML.fragment(rendered)
  end

  test "renders nothing without a flash message" do
    render_flash

    assert_empty rendered.strip
  end

  test "renders a notice as a success alert" do
    html = render_flash(notice: "Saved!")

    assert_includes html.at_css("div.alert-success[role=alert]").text, "Saved!"
    assert_nil html.at_css(".alert-danger")
  end

  test "renders an alert as a danger alert" do
    html = render_flash(alert: "Something went wrong")

    assert_includes html.at_css("div.alert-danger[role=alert]").text, "Something went wrong"
    assert_nil html.at_css(".alert-success")
  end

  test "renders both messages, notice first" do
    html = render_flash(notice: "Saved!", alert: "But check this")
    classes = html.css("div.alert").map { |div| div["class"] }

    assert_equal 2, classes.size
    assert_includes classes.first, "alert-success"
    assert_includes classes.last, "alert-danger"
  end

  test "each message can be dismissed" do
    html = render_flash(notice: "Saved!")

    assert html.at_css("div.alert-dismissible button.close[data-dismiss=alert]")
  end

  test "ignores other flash keys" do
    render_flash(timedout: true)

    assert_empty rendered.strip
  end
end
