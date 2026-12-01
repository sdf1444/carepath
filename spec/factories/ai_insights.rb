FactoryBot.define do
  factory :ai_insight do
    association :patient
    requested_by { patient.clinician }
    kind { "case_brief" }
    status { :pending }
    prompt_version { Ai::CaseBrief::PROMPT_VERSION }
    input_digest { "pending" }
    content { {} }
  end
end
