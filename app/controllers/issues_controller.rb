class IssuesController < ApplicationController
  def create
    issues = Issues.new(params[:repo])
    issues.each do |issue|
      Issue.find_or_create_by(
        repo: params[:repo],
        title: issue[:title],
        body: issue[:body],
        url: issue[:html_url],
      )
    end

    render json: {
      repo: params[:repo],
      issues_fetched: issues.count,
      cached_successfully: true
    }
  rescue Octokit::NotFound => e
    render json: { error: "Repo not found!" }, status: :not_found
  end
end
