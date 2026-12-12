class AddNotTodoDetailsToTweets < ActiveRecord::Migration[8.1]
  def change
    add_column :tweets, :reflection, :text
    add_column :tweets, :if_action, :string
    add_column :tweets, :then_action, :string
    add_column :tweets, :target_date, :date
    add_column :tweets, :status, :integer, default: 0, null: false
  end
end
