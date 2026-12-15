class TasksController < ApplicationController
  before_action :authenticate_user!
  
  def index
    @status = params[:status] if Task::STATUSES.include?(params[:status])
    @status_counts = Task.search(params[:query]).group(:status).count
    @sort = params[:sort] if Task::SORTABLE_COLUMNS.include?(params[:sort])
    @direction = params[:direction] == "desc" ? "desc" : "asc"
    @tasks = Task.search(params[:query]).with_status(@status).sorted_by(@sort, @direction).includes(:user)
  end

  def show
    @task = Task.find(params[:id])
    @comments = @task.comments.includes(:user).to_a
    @comment = @task.comments.new
    @users = User.all
  end

  def new
    @task = Task.new
  end

  def create
    @task = Task.new(task_params)
    # @task.user = User.first
    @task.user = current_user

    if @task.save
      redirect_to @task
    else
      render :new
    end
  end

  def edit
    @task = current_user.tasks.find(params[:id])
  end

  def update
    @task = current_user.tasks.find(params[:id])

    if @task.update(task_params)
      redirect_to @task
    else
      render :edit
    end
  end

  def destroy
    @task = current_user.tasks.find(params[:id])
    @task.destroy

    redirect_to tasks_path
  end
  private

  def task_params
    params.require(:task).permit(:title, :description, :status, :due_date)
  end
end