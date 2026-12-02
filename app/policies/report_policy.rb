class ReportPolicy < ApplicationPolicy
  def index?
    has_permission?(:view_reports)
  end
end
