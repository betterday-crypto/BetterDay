class ChangeUserIdToBigintOnBlogs < ActiveRecord::Migration[7.2] # バージョン番号は元のファイルに合わせる
  def change
    change_column :blogs, :user_id, :bigint
  end
end