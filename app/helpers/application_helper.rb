module ApplicationHelper
  include Pagy::Frontend

  def format_datetime(datetime)
    return nil if datetime.nil?
    datetime.strftime("%B %d, %Y at %I:%M %p")
  end

  # Helper to build pagination URL with page parameter while preserving existing query params
  def pagination_url(page)
    params_with_page = request.query_parameters.merge(page: page == 1 ? nil : page).compact
    if params_with_page.empty?
      request.path
    else
      "#{request.path}?#{params_with_page.to_query}"
    end
  end
end
