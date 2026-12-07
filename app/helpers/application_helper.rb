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

  def status_badge_class(status)
    STATUS_BADGE_CLASSES.fetch(status.to_s, "badge--neutral")
  end

  def role_badge_class(role_name)
    ROLE_BADGE_CLASSES.fetch(role_name.to_s, "badge--neutral")
  end
end
