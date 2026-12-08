module ApplicationHelper
  STATUS_BADGE_CLASSES = {
    "available" => "badge--success",
    "completed" => "badge--success",
    "ready" => "badge--accent",
    "preparing" => "badge--warning",
    "pending" => "badge--warning",
    "temporarily_unavailable" => "badge--warning",
    "unavailable" => "badge--danger",
    "cancelled" => "badge--danger"
  }.freeze

  ROLE_BADGE_CLASSES = {
    "Owner" => "badge--accent",
    "Manager" => "badge--success",
    "Staff" => "badge--neutral"
  }.freeze

  STATUS_BAR_FILL_CLASSES = {
    "completed" => "status-bar-fill--success",
    "pending" => "status-bar-fill--warning",
    "preparing" => "status-bar-fill--warning",
    "cancelled" => "status-bar-fill--danger"
  }.freeze

  def status_badge_class(status)
    STATUS_BADGE_CLASSES.fetch(status.to_s, "badge--neutral")
  end

  def status_bar_fill_class(status)
    STATUS_BAR_FILL_CLASSES.fetch(status.to_s, "")
  end

  def role_badge_class(role_name)
    ROLE_BADGE_CLASSES.fetch(role_name.to_s, "badge--neutral")
  end

  def nav_link_class(*controller_names)
    active = controller_names.include?(controller_name)
    active ? "sidebar-link is-active" : "sidebar-link"
  end

  def user_initials(user)
    user.name.to_s.split.first(2).map { |part| part[0] }.join.upcase.presence || "U"
  end

  def format_order_timestamp(time)
    local_time = time.in_time_zone

    if local_time.to_date == Date.current
      "Today, #{local_time.strftime('%I:%M %p')}"
    elsif local_time.year == Date.current.year
      local_time.strftime("%d %b, %I:%M %p")
    else
      local_time.strftime("%d %b %Y, %I:%M %p")
    end
  end
end
