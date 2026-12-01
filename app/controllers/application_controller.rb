class ApplicationController < ActionController::Base
  include Pundit::Authorization

  helper_method :current_user
  before_action :require_login
  rescue_from Pundit::NotAuthorizedError do
    redirect_to root_path, alert: "You are not authorised to perform this action."
  end
  private
  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end
  def require_login
    redirect_to login_path unless current_user
  end
end
