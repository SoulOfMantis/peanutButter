class AddBodyToSubmissionRatings < ActiveRecord::Migration[8.1]
  def change
    add_column :submission_ratings, :body, :text
  end
end
