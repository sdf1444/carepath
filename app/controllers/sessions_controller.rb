class SessionsController < ApplicationController
  skip_before_action :require_login
  rate_limit to: 5, within: 1.minute, only: :create

  def new; end
  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password])
      reset_session
      session[:user_id] = user.id
      redirect_to root_path, notice: "Welcome back, #{user.name}."
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_entity
    end
  end
  def destroy
    reset_session
    redirect_to login_path, notice: "Signed out."
  end
end
