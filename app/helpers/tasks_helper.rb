module TasksHelper
  def sort_link(label, column, sort, direction)
    active = sort == column
    next_direction = active && direction == "asc" ? "desc" : "asc"
    arrow = active ? content_tag(:span, direction == "asc" ? " ▲" : " ▼", "aria-hidden": "true") : "".html_safe

    link_to tasks_path(query: params[:query].presence, status: params[:status].presence,
                       sort: column, direction: next_direction),
            class: "text-reset" do
      safe_join([label, arrow])
    end
  end

  def owner_label(user)
    avatar = content_tag(:span, user.name.first.to_s.upcase, class: "avatar-sm mr-2")

    safe_join([avatar, user.name])
  end

  def due_date_label(task)
    return content_tag(:span, "Not set", class: "text-muted") if task.due_date.blank?

    label = task.due_date.strftime("%-d %b %Y")
    return label unless task.overdue?

    content_tag(:span, label, class: "text-danger font-weight-bold", title: "Overdue")
  end
end
