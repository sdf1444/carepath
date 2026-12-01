require "rails_helper"

RSpec.describe "Login requests" do
  it "normalizes login email addresses" do
    user = create(:user, email: "clinician@example.test")

    post "/login", params: { email: "  CLINICIAN@EXAMPLE.TEST  ", password: "password123" }

    expect(session[:user_id]).to eq(user.id)
  end
end
