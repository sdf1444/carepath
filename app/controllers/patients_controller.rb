class PatientsController < ApplicationController
  def index
    @patients = visible_patients
    @patients = @patients.where(stage: params[:stage]) if params[:stage].present?
    @patients = @patients.where("name ILIKE :q OR reference ILIKE :q", q: "%#{params[:q]}%") if params[:q].present?
    @patients = @patients.order(:name)
  end
  def show
    @patient = policy_scope(Patient).find(params[:id])
    authorize @patient
    @latest_ai_insight = @patient.ai_insights.order(created_at: :desc).first
  end
  private
  def visible_patients
    policy_scope(Patient)
  end
end
