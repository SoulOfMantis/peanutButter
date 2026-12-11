class PostsChannel < ApplicationCable::Channel
  def subscribed
    stream_from ("posts_gamejam#{params[:gamejam_id]}" + params[:jam_command_id].nil? "" : "_jam_command#{params[:jam_command_id]}")
  end

  def unsubscribed
    stop_all_streams
  end
end
