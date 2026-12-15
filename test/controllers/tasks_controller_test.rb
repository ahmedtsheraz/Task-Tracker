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

  # --- _status_badge partial ---

  test "index renders a badge for each status with the right colour" do
    ahmed = users(:ahmed)
    ahmed.tasks.create!(title: "Done task", status: "completed")

    get tasks_url

    assert_select "span.badge.badge-primary.p-2", text: "In progress"
    assert_select "span.badge.badge-warning.p-2", text: "Pending"
    assert_select "span.badge.badge-success.p-2", text: "Completed"
  end

  test "badge falls back to a neutral colour for an unknown status" do
    task = tasks(:rails_task)
    task.update_column(:status, "archived")

    get task_url(task)

    assert_select "span.badge.badge-secondary", text: "Archived"
  end

  test "show page renders the badge for the task status" do
    get task_url(tasks(:rails_task))

    assert_select "h2", text: tasks(:rails_task).title
    assert_select "span.badge.badge-primary.p-2", text: "In progress", count: 1
  end

  # --- _task partial (index rows) ---

  test "index renders one row per task through the task partial" do
    get tasks_url

    assert_select "tbody tr", count: Task.count
    assert_select "tbody td a", text: tasks(:rails_task).title
    assert_select "tbody td a", text: tasks(:blog_task).title
    assert_select "tbody a[href=?]", task_path(tasks(:rails_task)), text: tasks(:rails_task).title
  end

  test "index rows show the due date, or Not set when missing" do
    users(:ahmed).tasks.create!(title: "No due date task", status: "pending", due_date: nil)

    get tasks_url

    assert_select "tbody td", text: "20 Nov 2026"
    assert_select "tbody td", text: "Not set", count: 1
  end

  test "index rows do not show edit or delete actions" do
    get tasks_url

    assert_select "tbody a", text: "Edit", count: 0
    assert_select "tbody a", text: "Delete", count: 0
  end

  # --- _empty partial (render fallback) ---

  test "index shows the empty-state row when there are no tasks" do
    Task.destroy_all

    get tasks_url

    assert_response :success
    assert_select "tbody tr", count: 1
    assert_select "tbody td[colspan=?]", "4",
                  text: "No tasks found. Create your first task!"
  end

  test "index does not show the empty-state row when tasks exist" do
    get tasks_url

    assert_select "td[colspan]", count: 0
    assert_select "tbody", text: /No tasks found/, count: 0
  end

  test "task form offers every status with a readable label" do
    get new_task_url

    assert_select "select[name=?] option", "task[status]", count: Task::STATUSES.size
    assert_select "select[name=?] option[value=in_progress]", "task[status]", text: "In Progress"
    assert_select "select[name=?] option[value=pending]", "task[status]", text: "Pending"
    assert_select "select[name=?] option[value=completed]", "task[status]", text: "Completed"
  end

  # --- search and filter on the index ---

  test "index lists every task without search params" do
    get tasks_url

    assert_select "tbody tr", count: Task.count
  end

  test "index narrows the list by title query" do
    get tasks_url, params: { query: "blog" }

    assert_select "tbody tr", count: 1
    assert_select "tbody td a", text: tasks(:blog_task).title
  end

  test "index narrows the list by status" do
    get tasks_url, params: { status: "in_progress" }

    assert_select "tbody tr", count: 1
    assert_select "tbody td a", text: tasks(:rails_task).title
  end

  test "index combines query and status" do
    get tasks_url, params: { query: "rails", status: "pending" }

    assert_response :success
    assert_select "tbody td a", text: tasks(:rails_task).title, count: 0
  end

  test "index ignores an unknown status" do
    get tasks_url, params: { status: "bogus" }

    assert_response :success
    assert_select "tbody tr", count: Task.count
  end

  # --- search form ---

  test "index renders a GET search form with a query field" do
    get tasks_url

    assert_select "form[action=?][method=get]", tasks_path do
      assert_select "input[type=search][name=query]"
      assert_select "select", count: 0
      assert_select "input[name=status]", count: 0
      assert_select "input[type=submit][value=Search]"
    end
  end

  test "search form keeps the query and the active status" do
    get tasks_url, params: { query: "rails", status: "in_progress" }

    assert_select "input[name=query][value=rails]"
    assert_select "input[type=hidden][name=status][value=in_progress]"
  end

  test "clear link only appears while filtering" do
    get tasks_url
    assert_select "a", text: "Clear", count: 0

    get tasks_url, params: { query: "rails" }
    assert_select "a[href=?]", tasks_path, text: "Clear"
  end

  test "index says nothing matched when a search finds no tasks" do
    get tasks_url, params: { query: "zzz-no-such-task" }

    assert_select "tbody td[colspan]", text: "No tasks match your search."
  end

  test "index keeps the create-your-first-task message when there are no tasks at all" do
    Task.destroy_all

    get tasks_url

    assert_select "tbody td[colspan]", text: "No tasks found. Create your first task!"
  end

  # --- title link replaces the Show button ---

  test "index title links to the task and there is no actions column" do
    get tasks_url

    assert_select "thead th", count: 4
    assert_select "thead th", text: "Actions", count: 0
    assert_select "tbody a", text: "Show", count: 0
    assert_select "tbody tr:first-child td:first-child a[href=?]",
                  task_path(Task.first), text: Task.first.title
  end

  # --- due date display ---

  test "index shows overdue dates in red once they have passed" do
    travel_to Date.new(2026, 12, 15) do
      get tasks_url
    end

    assert_select "tbody td span.text-danger", text: "20 Nov 2026"
    assert_select "tbody td span.text-danger", text: "25 Nov 2026"
  end

  test "index does not show future dates in red" do
    travel_to Date.new(2026, 11, 1) do
      get tasks_url
    end

    assert_select "tbody td span.text-danger", count: 0
    assert_select "tbody td", text: "20 Nov 2026"
  end

  # --- search bar placement ---

  test "search form sits in the card header above the table" do
    get tasks_url

    assert_select "div.card > div.card-header form[action=?][method=get]", tasks_path
    assert_select "div.card-header + div.card-body table"
  end

  test "search form is not outside the card" do
    get tasks_url

    assert_select "div.container > form", count: 0
  end

  # --- task count footer ---

  test "index shows how many tasks are listed" do
    get tasks_url

    assert_select "div.card-footer", text: /\A\s*#{Task.count} tasks\s*\z/
  end

  test "index uses the singular for one task" do
    Task.where.not(id: tasks(:rails_task).id).destroy_all

    get tasks_url

    assert_select "div.card-footer", text: /\A\s*1 task\s*\z/
  end

  test "index shows matches out of the total while filtering" do
    get tasks_url, params: { query: "blog" }

    assert_select "div.card-footer", text: /\A\s*1 of #{Task.count} tasks\s*\z/
  end

  test "index shows no count when nothing is listed" do
    get tasks_url, params: { query: "zzz-no-such-task" }

    assert_select "div.card-footer", count: 0
  end

  # --- owner column ---

  test "index shows the owner of each task with an initial" do
    get tasks_url

    assert_select "thead th", text: "Owner"
    assert_select "tbody td span.avatar-sm", text: "A"
    assert_select "tbody td", text: /#{users(:ali).name}/
    assert_select "tbody td", text: /#{users(:ahmed).name}/
  end

  test "index loads task owners without a query per task" do
    8.times { |i| users(:ali).tasks.create!(title: "Extra #{i}", status: "pending") }
    user_selects = 0
    counter = lambda do |*, payload|
      user_selects += 1 if payload[:sql] =~ /\ASELECT .* FROM "users"/ && payload[:name] != "SCHEMA"
    end

    ActiveSupport::Notifications.subscribed(counter, "sql.active_record") do
      get tasks_url
    end

    assert_operator user_selects, :<=, 2
  end

  # --- status tabs ---

  test "index shows a tab per status with its count" do
    get tasks_url

    assert_select "ul.nav-pills li", count: Task::STATUSES.size + 1
    assert_select "ul.nav-pills a", text: /All\s+#{Task.count}/
    assert_select "ul.nav-pills a", text: /In Progress\s+1/
    assert_select "ul.nav-pills a", text: /Pending\s+1/
    assert_select "ul.nav-pills a", text: /Completed\s+0/
  end

  test "the All tab is active without a status" do
    get tasks_url

    assert_select "ul.nav-pills a.active", count: 1
    assert_select "ul.nav-pills a.active[aria-current=page]", text: /All/
  end

  test "the chosen status tab is active and filters the list" do
    get tasks_url, params: { status: "pending" }

    assert_select "ul.nav-pills a.active", text: /Pending/, count: 1
    assert_select "tbody tr", count: 1
    assert_select "tbody td a", text: tasks(:blog_task).title
  end

  test "an unknown status leaves the All tab active" do
    get tasks_url, params: { status: "bogus" }

    assert_select "ul.nav-pills a.active", text: /All/, count: 1
    assert_select "tbody tr", count: Task.count
  end

  test "tab links keep the search query" do
    get tasks_url, params: { query: "rails" }

    assert_select "ul.nav-pills a[href=?]", tasks_path(query: "rails", status: "pending")
    assert_select "ul.nav-pills a[href=?]", tasks_path(query: "rails")
  end

  test "tab counts follow the search query" do
    get tasks_url, params: { query: "rails" }

    assert_select "ul.nav-pills a", text: /All\s+1/
    assert_select "ul.nav-pills a", text: /Pending\s+0/
    assert_select "ul.nav-pills a", text: /In Progress\s+1/
  end

  test "tab links do not add empty parameters" do
    get tasks_url

    assert_select "ul.nav-pills a[href=?]", tasks_path, text: /All/
    assert_select "ul.nav-pills a[href=?]", tasks_path(status: "completed")
  end

  # --- description preview ---

  test "index shows a muted description under the title" do
    get tasks_url

    assert_select "tbody td small.text-muted", text: tasks(:rails_task).description
  end

  test "index shortens a long description" do
    users(:ahmed).tasks.create!(title: "Long one", status: "pending", description: "word " * 40)

    get tasks_url

    assert_select "tbody td small.text-muted", text: /\A.{80}\z/m
    assert_select "tbody td small.text-muted", text: /\.\.\.\z/
  end

  test "index shows no description line for a task without one" do
    Task.where.not(id: tasks(:rails_task).id).destroy_all
    tasks(:rails_task).update_column(:description, "")

    get tasks_url

    assert_select "tbody td small", count: 0
  end

  test "index escapes the description" do
    tasks(:rails_task).update_column(:description, "<script>alert(1)</script>")

    get tasks_url

    assert_select "tbody td script", count: 0
    assert_includes response.body, "&lt;script&gt;alert(1)&lt;/script&gt;"
  end

  # --- sortable columns ---

  def listed_titles
    css_select("tbody tr td:first-child a").map(&:text)
  end

  test "index sorts by title ascending and descending" do
    get tasks_url, params: { sort: "title", direction: "asc" }
    assert_equal [tasks(:blog_task).title, tasks(:rails_task).title], listed_titles

    get tasks_url, params: { sort: "title", direction: "desc" }
    assert_equal [tasks(:rails_task).title, tasks(:blog_task).title], listed_titles
  end

  test "index sorts by due date" do
    get tasks_url, params: { sort: "due_date", direction: "desc" }

    assert_equal [tasks(:blog_task).title, tasks(:rails_task).title], listed_titles
  end

  test "index ignores an unknown sort column" do
    get tasks_url, params: { sort: "id; DROP TABLE tasks", direction: "desc" }

    assert_response :success
    assert_select "tbody tr", count: Task.count
    assert_select "th[aria-sort=ascending], th[aria-sort=descending]", count: 0
  end

  test "sortable headers link to the next direction and mark the active one" do
    get tasks_url, params: { sort: "title", direction: "asc" }

    assert_select "th[aria-sort=ascending] a[href=?]", tasks_path(sort: "title", direction: "desc")
    assert_select "th[aria-sort=none] a[href=?]", tasks_path(sort: "status", direction: "asc")
    assert_select "th[aria-sort=none] a[href=?]", tasks_path(sort: "due_date", direction: "asc")
    assert_select "th", text: "Owner"
    assert_select "th a", text: "Owner", count: 0
  end

  test "sort links keep the search query and status" do
    get tasks_url, params: { query: "rails", status: "in_progress" }

    assert_select "th a[href=?]",
                  tasks_path(query: "rails", status: "in_progress", sort: "title", direction: "asc")
  end

  test "search form and status tabs keep the active sort" do
    get tasks_url, params: { sort: "title", direction: "desc" }

    assert_select "form input[type=hidden][name=sort][value=title]"
    assert_select "form input[type=hidden][name=direction][value=desc]"
    assert_select "ul.nav-pills a[href=?]", tasks_path(status: "pending", sort: "title", direction: "desc")
  end

  test "search form has no sort fields when not sorting" do
    get tasks_url

    assert_select "form input[name=sort]", count: 0
    assert_select "form input[name=direction]", count: 0
  end
end
