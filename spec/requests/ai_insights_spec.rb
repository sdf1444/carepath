require "rails_helper"

RSpec.describe "AI insight requests" do
  describe "POST /patients/:patient_id/ai_insights" do
    it "allows the assigned clinician to generate a brief" do
      patient = create(:patient)

      post "/login", params: { email: patient.clinician.email, password: "password123" }
      expect {
        post "/patients/#{patient.id}/ai_insights"
      }.to change(AiInsight, :count).by(1)

      expect(response).to redirect_to(patient_path(patient))
    end

    describe "GET /patients/:patient_id/ai_insights/export" do
      it "exports audit metadata for an authorized clinician" do
        patient = create(:patient)
        post "/login", params: { email: patient.clinician.email, password: "password123" }

        get "/patients/#{patient.id}/ai_insights/export"

        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/csv")
        expect(response.body).to include("prompt_version")
      end

      it "rejects audit export for an unrelated clinician" do
        patient = create(:patient)
        outsider = create(:user)

        post "/login", params: { email: outsider.email, password: "password123" }
        get "/patients/#{patient.id}/ai_insights/export"

        expect(response).to have_http_status(:not_found)
      end
    end

    it "rejects an unrelated clinician" do
      patient = create(:patient)
      outsider = create(:user)

      post "/login", params: { email: outsider.email, password: "password123" }
      post "/patients/#{patient.id}/ai_insights"

      expect(response).to have_http_status(:not_found)
      expect(AiInsight.count).to eq(0)
    end
  end
end
