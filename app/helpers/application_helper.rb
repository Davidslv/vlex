module ApplicationHelper
  def format_datetime(datetime)
    return nil if datetime.nil?
    datetime.strftime("%B %d, %Y at %I:%M %p")
  end
end
