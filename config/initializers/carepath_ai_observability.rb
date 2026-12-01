ActiveSupport::Notifications.subscribe("carepath.ai") do |_name, _start, _finish, _id, payload|
  Rails.logger.info(
    {
      event: "carepath.ai",
      insight_id: payload[:insight_id],
      patient_id: payload[:patient_id],
      status: payload[:status],
      model: payload[:model],
      prompt_version: payload[:prompt_version],
      duration_ms: payload[:duration_ms],
      error_class: payload[:error_class]
    }.compact.to_json
  )
end
