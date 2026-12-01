require "rails_helper"

RSpec.describe AiInsightPolicy do
  let(:patient) { create(:patient) }
  let(:insight) do
    AiInsight.create!(
      patient:,
      requested_by: patient.clinician,
      kind: "case_brief",
      prompt_version: Ai::CaseBrief::PROMPT_VERSION,
      input_digest: "pending",
      status: :pending
    )
  end

  it "allows the assigned clinician to view it" do
    expect(described_class.new(patient.clinician, insight).show?).to be(true)
  end

  it "rejects an unrelated clinician" do
    expect(described_class.new(create(:user), insight).show?).to be(false)
  end
end
