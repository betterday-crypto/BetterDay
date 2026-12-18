class BlogsController < ApplicationController
  before_action :authenticate_user!
  
  def index
    @blogs = current_user.blogs
    @month_date =
      if params[:start_date].present?
        Date.parse(params[:start_date]) rescue Date.current
      else
        Date.current
      end

    month_range = @month_date.beginning_of_month.beginning_of_day..@month_date.end_of_month.end_of_day
    completed_in_month = @blogs.where.not(completed_at: nil).where(completed_at: month_range)

    completed_count = completed_in_month.count
    early_count = completed_in_month.select(&:personal_deadline_achieved?).size
    on_time_count = completed_in_month.reject(&:personal_deadline_achieved?).select(&:actual_deadline_achieved?).size
    late_count = completed_count - early_count - on_time_count

    personal_rate = completed_count.positive? ? ((early_count.to_f / completed_count) * 100).round(1) : 0.0

    # 自分用の期限内に完了したタスクについて「自分用の期限より何日前に完了したか」の平均を計算
    early_diffs = completed_in_month.select(&:personal_deadline_achieved?).filter_map do |blog|
      next nil if blog.personal_deadline.blank?

      (blog.personal_deadline.to_date - blog.completed_at.to_date).to_i
    end
    avg_days_early = early_diffs.any? ? (early_diffs.sum.to_f / early_diffs.size).round(1) : nil

    @monthly_review = {
      completed_count: completed_count,
      early_count: early_count,
      on_time_count: on_time_count,
      late_count: late_count,
      personal_rate: personal_rate,
      avg_days_early: avg_days_early
    }
    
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
