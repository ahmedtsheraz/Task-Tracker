module TasksHelper
  def due_date_label(task)
    return content_tag(:span, "Not set", class: "text-muted") if task.due_date.blank?

    label = task.due_date.strftime("%-d %b %Y")
    return label unless task.overdue?

    content_tag(:span, label, class: "text-danger font-weight-bold", title: "Overdue")
  end
end
