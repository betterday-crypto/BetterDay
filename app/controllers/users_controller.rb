class UsersController < ApplicationController
    before_action :authenticate_user!

    def edit
        @user = current_user
        unless params[:id].to_s == @user.id.to_s
            redirect_to user_path(@user.id)
            return
        end
    end

    def update
        @user = current_user
        unless params[:id].to_s == @user.id.to_s
            redirect_to user_path(@user.id)
            return
        end
        
        if @user.update(user_params)
            redirect_to user_path(@user.id), notice: "BIG GOALを保存しました！"
        else
            render :edit, status: :unprocessable_entity
        end
    end

    def show
        @user = current_user

        unless params[:id].to_s == @user.id.to_s
            redirect_to user_path(@user.id)
            return
        end

        @tweets = @user.tweets.where(target_date: Date.current)

        incomplete_blogs = @user.blogs.where(completed_at: nil)

        today = Time.current.all_day

        @blogs = incomplete_blogs.where(personal_deadline: today)
        .or(incomplete_blogs.where(start_time: today))
        tomorrow = Date.current.tomorrow

        @upcoming_blogs = incomplete_blogs.reject do |blog|
        @blogs.include?(blog)
        end

        @upcoming_blogs = @upcoming_blogs.select do |blog|
        [blog.personal_deadline, blog.start_time].compact.any? do |deadline|
            deadline.to_date >= tomorrow
        end
        end

        @upcoming_blogs = @upcoming_blogs.sort_by do |blog|
        [blog.personal_deadline, blog.start_time].compact.select do |deadline|
            deadline.to_date >= tomorrow
        end.min
        end.first(5)

        @tweets = @user.tweets.where(target_date: Date.current)
        @past_tweets = @user.tweets.order(created_at: :desc)
        
        @due_blogs = current_user.blogs.where(completed_at: nil).select do |blog|
            (blog.personal_deadline.present? && blog.personal_deadline.to_date <= Date.current) ||
                (blog.start_time.present? && blog.start_time.to_date <= Date.current)
        end
    end

    private

    def user_params
        params.require(:user).permit(:big_goal)
    end

end

