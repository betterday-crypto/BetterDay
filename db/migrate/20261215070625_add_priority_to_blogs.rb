class AddPriorityToBlogs < ActiveRecord::Migration[8.1]
  def change
    add_column :blogs, :priority, :integer, default: 2, null: false
  end
end