class AddBigGoalToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :big_goal, :text
  end
end
