require 'rails_helper'

RSpec.describe "Transcriptions API", type: :request do
  describe "GET /summary/:id" do
    it "returns a summary for a transcript" do
      transcript = Transcript.create!(
        content: "Hello this is a sample conversation for testing summarization",
        language: "en",
        status: "completed"
      )

      get "/summary/#{transcript.id}"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json["summary"]).to be_present
    end
  end
end
