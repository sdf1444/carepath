require "rails_helper"

RSpec.describe AiCaseBriefJob do
  it "generates a brief for a pending insight" do
    patient = create(:patient)
    insight = AiInsight.create!(
      patient:,
      requested_by: patient.clinician,
      kind: "case_brief",
      status: :pending,
      prompt_version: Ai::CaseBrief::PROMPT_VERSION,
      input_digest: "pending"
    )

    described_class.perform_now(insight.id)

    expect(insight.reload).to be_completed
  end

  it "ignores an unknown insight" do
    expect { described_class.perform_now(-1) }.not_to raise_error
  end

  it "does not run completed insights again" do
    patient = create(:patient)
    insight = AiInsight.create!(
      patient:,
      requested_by: patient.clinician,
      kind: "case_brief",
      status: :completed,
      content: {
        "summary" => "Existing",
        "observations" => [],
        "suggested_actions" => [],
        "confidence" => "Low"
      },
      prompt_version: Ai::CaseBrief::PROMPT_VERSION,
      input_digest: "digest"
    )

    described_class.perform_now(insight.id)
    expect(insight.reload.content.fetch("summary")).to eq("Existing")
  end
end
