class NewsCrawlerService
  CONTENT_SELECTORS = %w[article [role=main] main .article-content .post-content .entry-content #content .content].freeze
  NOISE_SELECTORS = "script, style, nav, footer, header, aside, .ad, .advertisement, .sidebar, .comments, noscript".freeze
  MIN_CONTENT_LENGTH = 300

  def initialize(url)
    @url = url
  end

  def call
    content = fetch_with_http
    content = fetch_with_browser if content.length < MIN_CONTENT_LENGTH
    content
  end

  private

  def fetch_with_http
    uri = URI.parse(@url)
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 10, read_timeout: 15) do |http|
      request = Net::HTTP::Get.new(uri)
      request["User-Agent"] = "Mozilla/5.0 (compatible; NewsSummarizer/1.0)"
      http.request(request)
    end

    parse_html(response.body)
  rescue => e
    Rails.logger.warn("HTTP fetch failed for #{@url}: #{e.message}")
    ""
  end

  def fetch_with_browser
    browser = Ferrum::Browser.new(
      headless: true,
      timeout: 25,
      process_timeout: 30,
      browser_options: { "no-sandbox" => nil }
    )
    browser.goto(@url)
    browser.network.wait_for_idle(timeout: 10)
    html = browser.body
    parse_html(html)
  rescue => e
    Rails.logger.warn("Browser fetch failed for #{@url}: #{e.message}")
    ""
  ensure
    browser&.quit
  end

  def parse_html(html)
    doc = Nokogiri::HTML(html)
    doc.css(NOISE_SELECTORS).remove

    element = CONTENT_SELECTORS.filter_map { |sel| doc.at_css(sel) }.first || doc.at_css("body")
    element&.text&.gsub(/\s+/, " ")&.strip || ""
  end
end
