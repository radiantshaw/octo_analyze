class IssuesContext
  class NoIssuesForGivenRepo < StandardError; end

  def initialize(repo)
    @repo = repo
    @issues = Issue.where(repo: repo).limit(ENV["NUMBER_OF_ISSUES_TO_SEND_LLM"])
  end

  def analyze(prompt)
    created_prompt = <<~MARKDOWN
      Here is a list of GitHub issues that are open for the #{repo} repo.

      #{context}

      ---

      And here's a prompt that you need to use to analyse it:
      """
      #{prompt}
      """
    MARKDOWN

    response = Faraday.post(ENV["OLLAMA_API_URL"]) do |req|
      req.options.open_timeout = Integer(ENV["OLLAMA_CONNECTION_OPEN_TIMEOUT"])
      req.options.timeout = Integer(ENV["OLLAMA_CONNECTION_REQUEST_TIMEOUT"])
      req.headers["Content-Type"] = "application/json"
      req.body = {
        model: ENV["OLLAMA_MODEL"],
        messages: [
          { role: "system", content: "You are a helpful assistant." },
          { role: "user", content: created_prompt },
        ],
        stream: false
      }.to_json
    end

    json = JSON.parse(response.body)
    json.dig("message", "content")
  end

  private

  attr_reader :repo, :issues

  def context
    raise NoIssuesForGivenRepo if issues.size.zero?

    issues.reduce("") do |acc, issue|
      acc + <<~MARKDOWN

        ---

        ### #{issue.title}

        **URL:** #{issue.url}

        **Body:**

        #{issue.body}
      MARKDOWN
    end
  end
end
