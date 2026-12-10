require 'test_helper'

class CommentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:ahmed)
  end

  test "should create comment" do
    task = tasks(:rails_task)

    assert_difference "Comment.count", 1 do
      post task_comments_url(task), params: {
        comment: {
          body: "This is a request test comment."
        }
      }
    end

    assert_redirected_to task_url(task)
    assert_equal users(:ahmed), Comment.last.user
  end

  test "should get edit" do
    comment = comments(:second_comment)
    task = comment.task

    get edit_task_comment_url(task, comment)

    assert_response :success
  end

  test "should update comment" do
    comment = comments(:second_comment)
    task = comment.task

    patch task_comment_url(task, comment), params: {
      comment: { body: "Updated comment" }
    }

    assert_redirected_to task_url(task)
    assert_equal "Updated comment", comment.reload.body
  end

  test "should destroy comment" do
    comment = comments(:second_comment)
    task = comment.task

    assert_difference "Comment.count", -1 do
      delete task_comment_url(task, comment)
    end

    assert_redirected_to task_url(task)
  end

  test "should not create comment without a body" do
    task = tasks(:rails_task)

    assert_no_difference "Comment.count" do
      post task_comments_url(task), params: {
        comment: { body: "" }
      }
    end

    assert_response :unprocessable_entity
  end

  # --- _comment partial (rendered on the task page) ---

  test "task page renders each comment through the comment partial" do
    task = tasks(:rails_task)

    get task_url(task)

    assert_response :success
    assert_select "div.border.rounded", count: task.comments.count
    assert_select "div.border.rounded strong", text: users(:ali).name
    assert_select "div.border.rounded p", text: comments(:first_comment).body
    assert_select "div.border.rounded p", text: comments(:second_comment).body
  end

  test "each rendered comment links to its own nested edit and delete urls" do
    task = tasks(:rails_task)
    comment = comments(:second_comment)

    get task_url(task)

    assert_select "a[href=?]", edit_task_comment_path(task, comment), text: "Edit"
    assert_select "a[href=?][data-method=delete][data-confirm]",
                  task_comment_path(task, comment), text: "Delete"
  end

  test "task page does not list the blank comment built for the form" do
    task = tasks(:rails_task)

    get task_url(task)

    assert_select "div.border.rounded", count: 2
  end

  test "task page shows empty message when task has no comments" do
    get task_url(tasks(:blog_task))

    assert_response :success
    assert_select "div.border.rounded", count: 0
    assert_select "p.text-muted", text: "No comments yet. Be the first to comment!"
  end

  # --- _form partial (new comment on task page, edit page) ---

  test "task page renders the shared form for a new comment" do
    task = tasks(:rails_task)

    get task_url(task)

    assert_select "form[action=?][method=post]", task_comments_path(task) do
      assert_select "textarea[name=?][rows=3]", "comment[body]"
      assert_select "input[type=submit][value=?]", "Add Comment"
      assert_select "input[type=submit].btn-block", count: 0
    end
  end

  test "edit page renders the shared form with its own options" do
    comment = comments(:second_comment)
    task = comment.task

    get edit_task_comment_url(task, comment)

    assert_select "form[action=?]", task_comment_path(task, comment) do
      assert_select "input[name=_method][value=patch]"
      assert_select "textarea[name=?][rows=4]", "comment[body]", text: /#{comment.body}/
      assert_select "input[type=submit][value=?].btn-block", "Update Comment"
    end
  end

  test "failed create re-renders the task page with the form errors" do
    task = tasks(:rails_task)

    post task_comments_url(task), params: { comment: { body: "" } }

    assert_response :unprocessable_entity
    assert_select "div.alert-danger" do
      assert_select "h6", text: /1 error\s+prevented this comment from being saved/
      assert_select "li", text: "Body can't be blank"
    end
    assert_select "form[action=?]", task_comments_path(task)
    assert_select "input[type=submit][value=?]", "Add Comment"
  end

  test "failed update re-renders the edit form with errors" do
    comment = comments(:second_comment)
    task = comment.task

    patch task_comment_url(task, comment), params: { comment: { body: "" } }

    assert_response :unprocessable_entity
    assert_equal "I am also practicing Rails testing.", comment.reload.body
    assert_select "div.alert-danger li", text: "Body can't be blank"
    assert_select "input[type=submit][value=?].btn-block", "Update Comment"
  end

  test "no error box is shown on a fresh form" do
    get task_url(tasks(:rails_task))

    assert_select "div.alert-danger", count: 0
  end

  # --- ownership: only the author may change a comment ---

  test "edit and delete buttons are hidden on other users' comments" do
    task = tasks(:rails_task)
    other = comments(:first_comment)

    get task_url(task)

    assert_select "div.border.rounded p", text: other.body
    assert_select "a[href=?]", edit_task_comment_path(task, other), count: 0
    assert_select "a[href=?]", task_comment_path(task, other), count: 0
  end

  test "owning the task does not give control over another user's comment" do
    comment = comments(:first_comment)
    assert_equal users(:ahmed), comment.task.user

    assert_no_difference "Comment.count" do
      assert_raises(ActiveRecord::RecordNotFound) do
        delete task_comment_url(comment.task, comment)
      end
    end
  end

  test "cannot open the edit page of another user's comment" do
    comment = comments(:first_comment)

    assert_raises(ActiveRecord::RecordNotFound) do
      get edit_task_comment_url(comment.task, comment)
    end
  end

  test "cannot update another user's comment" do
    comment = comments(:first_comment)

    assert_raises(ActiveRecord::RecordNotFound) do
      patch task_comment_url(comment.task, comment),
            params: { comment: { body: "Hijacked" } }
    end

    assert_equal "Great work on this task!", comment.reload.body
  end
end
