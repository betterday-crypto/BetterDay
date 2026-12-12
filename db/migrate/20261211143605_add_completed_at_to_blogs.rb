class AddCompletedAtToBlogs < ActiveRecord::Migration[8.1]
  def change
    add_column :blogs, :completed_at, :datetime
  end
end
