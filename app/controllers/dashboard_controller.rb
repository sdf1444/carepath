class DashboardController < ApplicationController
  def index
    @patients = visible_patients.order(:next_action_on)
  end
  private
  def visible_patients
    policy_scope(Patient)
  end
end
