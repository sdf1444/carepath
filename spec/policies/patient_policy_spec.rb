require "rails_helper"

RSpec.describe PatientPolicy do
  subject(:policy) { described_class.new(user, patient) }

  let(:patient) { create(:patient) }
  let(:user) { patient.clinician }

  it "allows the assigned clinician" do
    expect(policy.show?).to be(true)
    expect(policy.generate_ai_insight?).to be(true)
  end

  it "rejects an unrelated clinician" do
    unrelated = create(:user)
    expect(described_class.new(unrelated, patient).show?).to be(false)
  end

  it "allows a clinical lead" do
    lead = create(:user, role: :clinical_lead)
    expect(described_class.new(lead, patient).show?).to be(true)
  end

  it "scopes clinicians to their own caseload" do
    assigned = create(:patient, clinician: user)
    unrelated = create(:patient)

    scoped = described_class::Scope.new(user, Patient.all).resolve
    expect(scoped).to include(patient, assigned)
    expect(scoped).not_to include(unrelated)
  end
end
