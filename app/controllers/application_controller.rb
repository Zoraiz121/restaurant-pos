class ApplicationController < ActionController::Base
  include Pundit::Authorization

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Handles unauthorized actions consistently across the application.
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def user_not_authorized
    render plain: "You are not authorized to perform this action.",
           status: :forbidden
  end

  def after_sign_out_path_for(_resource_or_scope)
    new_user_session_path
  end
end
