class AddPersonalDeadlineToBlogs < ActiveRecord::Migration[8.1]
  def change
    add_column :blogs, :personal_deadline, :datetime
  end
end
