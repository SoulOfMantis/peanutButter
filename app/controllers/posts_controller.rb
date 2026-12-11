class PostsController < ApplicationController
  allow_unauthenticated_access only: %i[ index show ]
  before_action :resume_session, only: %i[ show edit update destroy index ] 
  before_action :set_post, only: %i[ show edit update destroy ] 

  def index
    @author = JamCommand.find_by id: params[:jam_command_id]
    @gamejam = Gamejam.find_by id: params[:gamejam_id]
    if !@author.nil?
      @posts = @author.posts.order created_at: :desc
    elsif !@gamejam.nil?
      redirect_to gamejam_path(@gamejam), status: :forbidden and return unless (@gamejam.accessible?)     
      @posts = @gamejam.posts.order created_at: :desc
    else
      render_404
    end    
  end

  def show
    unless @post.accessible?
      redirect_to gamejam_jam_command_posts_path(@post.joined_jam, @post.jam_command, @post), status: :forbidden and return
    end
  end

  def new
    unless (JamCommand.find params[:jam_command_id]).accessible?
      redirect_to gamejam_jam_command_posts_path(@post.joined_jam, @post.jam_command, @post), status: :forbidden and return
    end   
 
    @post = Post.new
  end

  def create
    @post = Post.new(post_params)
    @post.jam_command = JamCommand.find params[:jam_command_id]
    unless @post.jam_command.accessible?
      redirect_to gamejam_jam_command_posts_path(@post.joined_jam, @post.jam_command, @post), status: :forbidden and return
    end    

    if @post.save
      broadcast_post @post
      redirect_to [@post.joined_jam, @post.jam_command, @post]
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    unless Current.user.is_admin? or @post.accessible? and @post.authored_by_current_user?
      redirect_to [@post.joined_jam, @post.jam_command, @post], status: :forbidden and return
    end
  end

  def update
    unless Current.user.is_admin? or @post.accessible? and @post.authored_by_current_user?
      redirect_to [@post.joined_jam, @post.jam_command, @post], status: :forbidden and return
    end

    if @post.update(post_params)
      redirect_to [@post.joined_jam, @post.jam_command, @post]
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    unless Current.user.is_admin? or @post.accessible? and @post.authored_by_current_user?
      redirect_to [@post.joined_jam, @post.jam_command, @post], status: :forbidden and return
    end

    @post.destroy
    redirect_to action: :index
  end

  private
    def set_post
      @post = Post.find(params[:id])      
    end

    def post_params
      params.expect(post: [ :title, :summary, :body, :status])
    end

    def broadcast_post(post)
      data = {created_at: post.created_at.to_fs(:long_ordinal), title: post.title, gamejam_id: post.joined_jam.id, jam_command_id: post.jam_command.id, post_id: post.id, jam_command_name: post.jam_command.name, summary: post.summary}
      ActionCable.server.broadcast "posts_gamejam#{post.joined_jam.id}_jam_command#{post.jam_command.id}", data
      ActionCable.server.broadcast "posts_gamejam#{post.joined_jam.id}", data

    end
end
