class AnalysisController < ApplicationController
  def create
    analysis = IssuesContext.new(params[:repo]).analyze(params[:prompt])

    render json: { analysis: analysis }
  rescue Faraday::Error => e
    render json: { error: e.message }
  end
end
