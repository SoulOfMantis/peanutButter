class PostsController < ApplicationController
  allow_unauthenticated_access only: %i[ index show ]
  before_action :resume_session, only: %i[ show edit update destroy index ] 
  before_action :set_post, only: %i[ show edit update destroy ] 

  def index
    @author = JamCommand.find_by id: params[:jam_command_id]
    @gamejam = Gamejam.find_by id: params[:gamejam_id]
    if !@author.nil?
      @posts = @author.posts
    elsif !@gamejam.nil?
      redirect_to gamejam_path(@gamejam), status: :forbidden and return unless (@gamejam.accessible?)     
      @posts = @gamejam.posts
    else
      render_404
    end    
  end

  def show
    unless @post.accessible?
      redirect_to action: :index, status: :forbidden and return
    end
  end

  def new
    unless (JamCommand.find params[:jam_command_id]).accessible?
      redirect_to action: :index, status: :forbidden and return
    end   
 
    @post = Post.new
  end

  def create
    @post = Post.new(post_params)
    @post.jam_command = JamCommand.find params[:jam_command_id]
    unless @post.jam_command.accessible?
      redirect_to action: :index, status: :forbidden and return
    end    

    if @post.save
      redirect_to action: :show
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    unless @post.accessible? and @post.authored_by_current_user?
      redirect_to action: :show, status: :forbidden and return
    end
  end

  def update
    unless @post.accessible? and @post.authored_by_current_user?
      redirect_to action: :show, status: :forbidden and return
    end

    if @post.update(post_params)
      redirect_to action: :show
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    unless @post.accessible? and @post.authored_by_current_user?
      redirect_to action: :show, status: :forbidden and return
    end

    @post.destroy
    redirect_to action: :index
  end

  private
    def set_post
      @post = Post.find(params[:id])      
    end

    def post_params
      params.expect(post: [ :title, :summary, :body])
    end
end
