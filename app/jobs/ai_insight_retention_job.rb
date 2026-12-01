class AiInsightRetentionJob < ApplicationJob
  queue_as :low

  def perform(retention_days: 90)
    cutoff = retention_days.to_i.clamp(1, 3650).days.ago
    deleted = AiInsight.where(created_at: ...cutoff).delete_all
    Rails.logger.info("carepath.ai.retention deleted_count=#{deleted} cutoff=#{cutoff.iso8601}")
  end
end
