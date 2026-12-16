class BlogsController < ApplicationController
  before_action :authenticate_user!
  
  def index
    @blogs = current_user.blogs
  end

  def new
    @blog = Blog.new
  end

  def show
    @blog = current_user.blogs.find(params[:id])
  end

  def create
    @blog = current_user.blogs.build(blog_params)

    if @blog.save
      redirect_to list_blogs_path, notice: "タスクを登録しました"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @blog = current_user.blogs.find(params[:id])
    @blog.destroy
    redirect_to blogs_path, notice:"削除しました"
  end

  def edit
    @blog = current_user.blogs.find(params[:id])
  end

  def update
    @blog = current_user.blogs.find(params[:id])
    if @blog.update(blog_params)
      redirect_to list_blogs_path, notice: "編集しました"
    else
      render 'edit'
    end
  end

  def complete
    @blog = current_user.blogs.find(params[:id])

    if @blog.completed?
      redirect_to list_blogs_path, status: :see_other
      return
    end

    if @blog.update(completed_at: Time.current)
      redirect_to list_blogs_path, notice: "タスクを完了", status: :see_other
    else
      redirect_to list_blogs_path, alert: @blog.errors.full_messages.join(", "), status: :see_other
    end
  end

  def uncomplete
    @blog = current_user.blogs.find(params[:id])

    if @blog.update(completed_at: nil)
      redirect_to list_blogs_path, notice: "タスクを未完了に戻しました", status: :see_other
    else
      redirect_to list_blogs_path, alert: @blog.errors.full_messages.join(", "), status: :see_other
    end
  end

  def list
    @incomplete_blogs = current_user.blogs
      .where(completed_at: nil)
      .order(priority: :asc, personal_deadline: :asc, created_at: :desc)

    @completed_blogs = current_user.blogs
      .where.not(completed_at: nil)
      .order(priority: :asc, completed_at: :desc)
  end

  private

  def blog_parameter
    params.require(:blog).permit(
      :title,
      :content,
      :start_time,
      :personal_deadline
    )
  end

  def blog_params
    params.require(:blog).permit(:title, :personal_deadline, :start_time, :content, :priority)
  end
end
