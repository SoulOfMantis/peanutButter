class Post < ApplicationRecord
  belongs_to :jam_command
  has_one :joined_jam, through: :jam_command
  after_create_commit -> {
    broadcast_prepend_later_to(command_posts_stream, target: "posts", partial: "posts/post")
    broadcast_prepend_later_to(gamejam_posts_stream, target: "posts", partial: "posts/post")
  }
  after_update_commit -> {
    broadcast_replace_later_to(command_posts_stream, target: "post_#{id}", partial: "posts/post")
    broadcast_replace_later_to(gamejam_posts_stream, target: ActionView::RecordIdentifier.dom_id(self), partial: "posts/post")
  }
  after_destroy_commit -> {
    broadcast_remove_to(command_posts_stream, target: ActionView::RecordIdentifier.dom_id(self))
    broadcast_remove_to(gamejam_posts_stream, target: ActionView::RecordIdentifier.dom_id(self))
  }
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

private
  def command_posts_stream
    "posts_gamejam#{joined_jam.id}_jam_command#{jam_command.id}"
  end

  def gamejam_posts_stream
    "posts_gamejam#{joined_jam.id}"
  end

end
