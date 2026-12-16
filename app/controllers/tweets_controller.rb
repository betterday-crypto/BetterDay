class TweetsController < ApplicationController

    before_action :authenticate_user!, only:[:index, :create, :update, :destroy, :achieve, :fail]
   
  def top
  end

  def index
    @tweets = current_user.tweets.where(target_date: Date.current, status: 0)
    @tweet = current_user.tweets.find_by(target_date: Date.current.tomorrow) || Tweet.new
    @past_tweets = current_user.tweets.where(status: 1).order(target_date: :desc, created_at: :desc)
  end

  def create
    @tweet = current_user.tweets.find_by(target_date: Date.current.tomorrow) || current_user.tweets.build
    @tweet.assign_attributes(tweet_params)
    @tweet.target_date = Date.current.tomorrow

    if @tweet.save
     redirect_to tweets_path, notice: "明日のNot To Doを登録しました"
    else
      @tweets = current_user.tweets.where(
        target_date: Date.current, status: 0
      )
      @past_tweets = current_user.tweets.where(status: 1).order(target_date: :desc, created_at: :desc)
      render :index, status: :unprocessable_entity
    end
  end

  def show
    @tweet = Tweet.find(params[:id])
  end

  def edit
    @tweet = current_user.tweets.find(params[:id])
  end

  def update
    @tweet = current_user.tweets.find(params[:id])
    @tweet.assign_attributes(tweet_params)
    @tweet.target_date ||= Date.current.tomorrow

    if @tweet.save
      redirect_to tweets_path, notice: "明日のNot To Doを更新しました！"
    else
      @tweets = current_user.tweets.where(target_date: Date.current, status: 0)
      @past_tweets = current_user.tweets.where(status: 1).order(target_date: :desc, created_at: :desc)
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    @tweet = current_user.tweets.find(params[:id])
    @tweet.destroy

    redirect_to tweets_path
  end

  def achieve
    @tweet = current_user.tweets.find(params[:id])

    if @tweet.target_date == Date.current
      @tweet.update!(status: 1)
    end

    redirect_to tweets_path
  end

  def fail
    @tweet = current_user.tweets.find(params[:id])

    if @tweet.target_date == Date.current
      @tweet.update!(status: 2)
    end

    redirect_to tweets_path
  end

  

  private

  def tweet_params
    params.require(:tweet).permit(:title, :body, :reflection, :if_action, :then_action, :target_date)
  end


end
