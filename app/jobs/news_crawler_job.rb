class NewsCrawlerJob < ApplicationJob
  queue_as :default

  def perform(news_id)
    news = News.find(news_id)
    news.update!(status: :processing)

    content = NewsCrawlerService.new(news.url).call
    result = NewsSummarizerService.new(content).call

    news.update!(
      parsed_content: content,
      summarize: result[:summary],
      language: result[:language],
      sentiment: result[:sentiment],
      topics: result[:topics],
      raw_response: result[:raw_response],
      status: :completed
    )
  rescue => e
    news&.update!(status: :failed)
    Rails.logger.error("NewsCrawlerJob failed for news##{news_id}: #{e.message}")
    raise
  end
end
