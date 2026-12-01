namespace :ai do
  desc "Delete AI insights older than CAREPATH_AI_RETENTION_DAYS (default: 90)"
  task retention: :environment do
    retention_days = ENV.fetch("CAREPATH_AI_RETENTION_DAYS", "90").to_i
    raise ArgumentError, "CAREPATH_AI_RETENTION_DAYS must be between 1 and 3650" unless retention_days.between?(1, 3650)

    cutoff = retention_days.days.ago
    deleted = AiInsight.where(created_at: ...cutoff).delete_all
    puts "Deleted #{deleted} AI insight(s) older than #{cutoff.iso8601}"
  end
end
