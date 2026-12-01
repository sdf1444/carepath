class AiCaseBriefJob < ApplicationJob
  queue_as :default

  def perform(ai_insight_id)
    insight = AiInsight.find_by(id: ai_insight_id)
    return unless insight&.pending?

    insight.with_lock do
      return unless insight.pending?

      Ai::CaseBrief.new(insight:).call
    end
  rescue ActiveRecord::RecordNotFound
    # The insight may have been removed while the job was queued.
  end
end
