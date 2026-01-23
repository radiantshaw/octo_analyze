class IssuesController < ApplicationController
  def create
    Issues.new(params[:repo]).each do |issue|
      Issue.find_or_create_by(
        repo: params[:repo],
        title: issue[:title],
        body: issue[:body],
        url: issue[:html_url],
      )
    end

    render json: { success: true }
  end
end
