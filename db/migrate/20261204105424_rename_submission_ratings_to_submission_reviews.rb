class RenameSubmissionRatingsToSubmissionReviews < ActiveRecord::Migration[8.1]
  def change
    rename_table :submission_ratings, :submission_reviews
  end
end
