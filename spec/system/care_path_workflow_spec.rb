require "rails_helper"

RSpec.describe "CarePath workflow", type: :system do
  def sign_in(user)
    visit login_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password123"
    click_button "Sign in"
  end

  it "signs in and opens an assigned patient's record" do
    patient = create(:patient)

    sign_in(patient.clinician)

    expect(page).to have_content("Clinician caseload")
    click_link patient.name

    expect(page).to have_content("Patient record")
    expect(page).to have_content(patient.reference)
    expect(page).to have_content("Synthetic case brief")
  end

  it "filters the patient directory" do
    clinician = create(:user)
    create(:patient, clinician:, name: "Alice Example", reference: "CP-SYSTEM-1")
    create(:patient, clinician:, name: "Bob Example", reference: "CP-SYSTEM-2", stage: :review)

    sign_in(clinician)
    visit patients_path
    fill_in "Search patients", with: "Alice"
    click_button "Apply filters"

    expect(page).to have_content("Alice Example")
    expect(page).not_to have_content("Bob Example")
  end

  it "generates an AI brief state from the patient record" do
    patient = create(:patient)

    sign_in(patient.clinician)
    visit patient_path(patient)
    click_button "Generate brief"

    expect(page).to have_content("Generating the case brief")
    expect(AiInsight.where(patient:, kind: "case_brief", status: :pending)).to exist
  end

  it "does not expose another clinician's patient record" do
    patient = create(:patient)
    outsider = create(:user)

    sign_in(outsider)
    visit patient_path(patient)

    expect(page.status_code).to eq(404)
  end

  it "signs out from the main navigation" do
    user = create(:user)

    sign_in(user)
    click_button "Sign out"

    expect(page).to have_current_path(login_path)
    expect(page).to have_content("Welcome to CarePath")
  end
end
