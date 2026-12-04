class SubmissionReviewsController < ApplicationController
  before_action :set_submission

  def new
    @review = SubmissionReview.new
  end

 def create
    unless @submission.accessible? and !@submission.authored_by_current_user? and !@submission.reviewed_by_current_user?
      redirect_to gamejam_submissions_path, status: :forbidden and return
    end

    @review = @submission.submission_reviews.new review_params
    if @review.save
      redirect_to gamejam_submission_path(@submission.joined_jam, @submission), notice: "Review was created successfully."
    else
      render :new, status: :unprocessable_content
    end
 end

  private
    def set_submission
      @submission = JamSubmission.find params[:submission_id]
    end

    def review_params
      params.expect( submission_review: [:rating, :body]).with_defaults user: Current.user 
    end
end
