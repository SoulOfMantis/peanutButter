class Post < ApplicationRecord
  belongs_to :jam_command
  has_one :joined_jam, through: :jam_command

  validates :title, presence: true
  validates :summary, presence: true
  validates :body, presence: true
  validates :jam_command, presence: true
  validates :status, presence: true, inclusion: { in: %w(Draft Published), message: "%{value} is not a valid status"}

 def published?
    status != "Draft"
  end

  def draft?
    status == "Draft"
  end

  def accessible?
    Current.user.is_admin? or jam_command.accessible? and (published? or authored_by_current_user?)
  end

  def authored_by? (user_id)
    jam_command.members.exists? user_id
  end

  def authored_by_current_user?
    !Current.nil? and !Current.session.nil? and (authored_by? Current.session.user.id)
  end

end
