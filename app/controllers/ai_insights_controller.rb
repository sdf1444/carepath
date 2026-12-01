class AiInsightsController < ApplicationController
  before_action :set_patient
  rate_limit to: 10, within: 1.minute, by: -> { current_user&.id }, only: :create
  require "csv"

  def create
    authorize @patient, :generate_ai_insight?
    raise Pundit::NotAuthorizedError unless within_daily_generation_limit?
    insight = @patient.ai_insights.pending.find_by(kind: "case_brief")

    insight ||= create_pending_insight
    AiCaseBriefJob.perform_later(insight.id) unless insight.completed? || insight.failed?
    redirect_to patient_path(@patient), notice: "AI case brief is being generated."
  end

  def status
    insight = @patient.ai_insights.find(params[:id])
    authorize insight
    render json: {
      status: insight.status,
      completed: insight.completed?,
      failed: insight.failed?
    }
  end

  def export
    authorize @patient, :show?
    insights = @patient.ai_insights.includes(:requested_by).order(created_at: :desc)

    csv = CSV.generate do |row|
      row << %w[id status kind prompt_version model input_tokens output_tokens estimated_cost created_at requested_by]
      insights.find_each do |insight|
        row << [
          insight.id,
          insight.status,
          insight.kind,
          insight.prompt_version,
          insight.model,
          insight.input_tokens,
          insight.output_tokens,
          insight.estimated_cost,
          insight.created_at.iso8601,
          insight.requested_by.name
        ]
      end
    end

    send_data csv,
      filename: "carepath-ai-audit-#{@patient.reference}-#{Date.current.iso8601}.csv",
      type: "text/csv",
      disposition: "attachment"
  end

  private

  def set_patient
    @patient = policy_scope(Patient).find(params[:patient_id])
  end

  def create_pending_insight
    @patient.ai_insights.create!(
      requested_by: current_user,
      kind: "case_brief",
      prompt_version: Ai::CaseBrief::PROMPT_VERSION,
      input_digest: "pending",
      status: :pending
    )
  rescue ActiveRecord::RecordNotUnique
    @patient.ai_insights.pending.find_by!(kind: "case_brief")
  end

  def within_daily_generation_limit?
    limit = ENV.fetch("CAREPATH_AI_DAILY_LIMIT", "20").to_i
    limit.positive? &&
      @patient.ai_insights.where(created_at: Time.current.beginning_of_day..Time.current).count < limit
  end
end
