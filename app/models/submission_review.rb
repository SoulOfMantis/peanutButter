class SubmissionReview < ApplicationRecord
  belongs_to :user
  belongs_to :jam_submission

  validates :rating, numericality: { only_integer: true, in: 1..10 }
end
