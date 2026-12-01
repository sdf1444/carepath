require "rails_helper"

RSpec.describe AiInsightRetentionJob do
  it "deletes only insights beyond the retention window" do
    old_patient = create(:patient)
    old_insight = create(
      :ai_insight,
      patient: old_patient,
      status: :completed,
      content: {
        "summary" => "Old brief",
        "observations" => [],
        "suggested_actions" => [],
        "confidence" => "Low"
      },
      created_at: 91.days.ago
    )
    recent_insight = create(:ai_insight, patient: old_patient, created_at: 30.days.ago)

    described_class.perform_now(retention_days: 90)

    expect(AiInsight.exists?(old_insight.id)).to be(false)
    expect(AiInsight.exists?(recent_insight.id)).to be(true)
  end
end
