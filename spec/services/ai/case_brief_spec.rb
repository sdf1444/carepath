require "rails_helper"

RSpec.describe Ai::CaseBrief do
  let(:patient) { create(:patient, stage: :treatment, next_action: "Review outcome") }
  let(:user) { patient.clinician }
  let(:insight) do
    AiInsight.create!(
      patient:,
      requested_by: user,
      kind: "case_brief",
      status: :pending,
      prompt_version: described_class::PROMPT_VERSION,
      input_digest: "pending"
    )
  end

  it "generates a valid deterministic case brief" do
    result = described_class.new(insight:).call
    expect(result).to be_completed
    expect(result.content.fetch("summary")).to include(patient.reference)
    expect(result.content.fetch("observations")).to be_an(Array)
    expect(result.content.fetch("suggested_actions")).to be_an(Array)
    expect(result.model).to eq("carepath-deterministic-v1")
    expect(result.input_digest).not_to eq("pending")
  end

  it "does not regenerate a completed insight" do
    insight.update!(status: :completed, content: {
      "summary" => "Existing brief",
      "observations" => [],
      "suggested_actions" => [],
      "confidence" => "Low"
    })

    result = described_class.new(insight:).call
    expect(result.content.fetch("summary")).to eq("Existing brief")
  end
end
