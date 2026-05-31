class NewsSummarizerService
  MODEL = "gpt-4o-mini"
  MAX_CONTENT_CHARS = 12_000

  SYSTEM_PROMPT = <<~PROMPT.freeze
    You are a news analyst. Analyze the provided news content and return a JSON object with exactly these keys:
    - summary: a concise 2-3 paragraph summary of the article
    - language: ISO 639-1 code (e.g. "en", "id", "es")
    - sentiment: one of "positive", "negative", "neutral", or "mixed"
    - topics: array of up to 5 relevant topic strings (e.g. ["technology", "AI", "regulation"])
  PROMPT

  def initialize(content)
    @content = content.truncate(MAX_CONTENT_CHARS)
    @client = OpenAI::Client.new(access_token: Rails.application.credentials.openai_api_key!)
  end

  def call
    response = @client.chat(
      parameters: {
        model: MODEL,
        response_format: { type: "json_object" },
        messages: [
          { role: "system", content: SYSTEM_PROMPT },
          { role: "user", content: "Analyze this news content:\n\n#{@content}" }
        ]
      }
    )

    result = JSON.parse(response.dig("choices", 0, "message", "content"))

    {
      summary: result["summary"],
      language: result["language"],
      sentiment: result["sentiment"],
      topics: Array(result["topics"]),
      raw_response: response
    }
  end
end
