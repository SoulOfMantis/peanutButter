class CreateSubmissionRatings < ActiveRecord::Migration[8.1]
  def change
    create_table :submission_ratings do |t|
      t.belongs_to :jam_submission
      t.belongs_to :user
      t.integer :rating

      t.timestamps
    end
  end
end
