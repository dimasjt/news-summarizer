class News < ApplicationRecord
  serialize :topics, coder: JSON, default: []
  serialize :raw_response, coder: JSON

  enum :status, {
    pending: "pending",
    processing: "processing",
    completed: "completed",
    failed: "failed"
  }

  validates :url, presence: true, format: { with: /\Ahttps?:\/\/.+/, message: "must be a valid http/https URL" }

  before_validation :extract_host

  after_update_commit -> { broadcast_replace_to "news", partial: "news/news", locals: { news: self } }

  private

  def extract_host
    return unless url.present?
    self.host = URI.parse(url).host
  rescue URI::InvalidURIError
    nil
  end
end
