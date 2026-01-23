class AnalysisController < ApplicationController
  def create
    analysis = IssuesContext.new(params[:repo]).analyze(params[:prompt])

    render json: { analysis: analysis }
  rescue IssuesContext::NoIssuesForGivenRepo => e
    render json: { error: "Repo not scanned. Please scan the repo by hitting `/sync` first!" }, status: :not_found
  rescue Faraday::Error => e
    render json: { error: e.message }, status: :bad_gateway
  end
end
