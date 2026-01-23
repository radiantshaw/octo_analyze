class Issues
  include Enumerable

  def initialize(repo)
    @repo = repo
  end

  def each(&block)
    (@issues ||= client.issues(repo, state: "open")).each do |issue|
      block.call(issue)
    end
  end

  private

  attr_reader :repo

  def client
    Octokit::Client.new(access_token: ENV["GITHUB_ACCESS_TOKEN"])
  end
end
