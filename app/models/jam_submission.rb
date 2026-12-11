class JamSubmission < ApplicationRecord
  has_one_attached :game_build
  has_many :submission_reviews, dependent: :destroy
  belongs_to :jam_command
  has_many :members, class_name: "User", through: :jam_command
  has_one :joined_jam, class_name: "Gamejam", through: :jam_command

  validates :name, presence: true, length: { in: 6..25 }
  validates :jam_command, presence: true
  validates :status, presence: true, inclusion: { in: %w(Draft Published), message: "%{value} is not a valid status"}

  def published?
    status != "Draft"
  end

  def draft?
    status == "Draft"
  end

  def accessible?
    joined_jam.theme_available? and (published? or authored_by_current_user? or Current.user.is_admin?)
  end

  def authored_by? (user_id)
    members.exists? user_id
  end

  def authored_by_current_user?
    !Current.nil? and !Current.session.nil? and (authored_by? Current.session.user.id)
  end

  def reviewed_by? (user_id)
    submission_reviews.exists?(user_id: user_id)
  end

  def reviewed_by_current_user?
    !Current.nil? and !Current.session.nil? and (reviewed_by? Current.session.user.id)
  end

  def editable?
    accessible? and (authored_by_current_user? or Current.user.is_admin?) and !joined_jam.finished?  
  end

  def rating
    return -1 if submission_reviews.size < 2

    submission_reviews.select(:rating).sum {|r| r.rating}.to_f / submission_reviews.size
  end

end
