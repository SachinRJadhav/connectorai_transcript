class TranscriptionsController < ApplicationController
  protect_from_forgery with: :null_session

  def index
    @transcripts = Transcript.order(created_at: :desc)
  end

  def create
    @transcript = Transcript.new(transcript_params)
    if @transcript.save
      summary = SimpleSummarizer.new(@transcript.content).summarize
      @transcript.update(summary: summary, status: :completed)
      render json: { id: @transcript.id, summary: summary }, status: :created
    else
      render json: { errors: @transcript.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def summary
    transcript = Transcript.find(params[:id])

    summary_text = if transcript.summary.present?
                     transcript.summary
                   else
                     SimpleSummarizer.new(transcript.content).summarize
                   end

    render json: { summary: summary_text }
  end

  private

  def transcript_params
    params.require(:transcript).permit(:content, :language, :duration_ms)
  end
end
