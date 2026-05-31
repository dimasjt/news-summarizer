class NewsController < ApplicationController
  def index
    @news_list = News.order(created_at: :desc)
    @news = News.new
  end

  def create
    @news = News.new(news_params)

    if @news.save
      NewsCrawlerJob.perform_later(@news.id)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to news_index_path }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("news_form", partial: "news/form", locals: { news: @news })
        end
        format.html do
          @news_list = News.order(created_at: :desc)
          render :index, status: :unprocessable_entity
        end
      end
    end
  end

  def retry
    @news = News.find(params[:id])
    @news.update!(status: :pending)
    NewsCrawlerJob.perform_later(@news.id)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(dom_id(@news), partial: "news/news", locals: { news: @news })
      end
      format.html { redirect_to news_index_path }
    end
  end

  private

  def news_params
    params.require(:news).permit(:url)
  end
end
