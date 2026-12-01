require "rails_helper"

RSpec.describe AiInsight do
  it "allows pending insights with empty content" do
    insight = build(
      :ai_insight,
      status: :pending,
      content: {}
    )

    expect(insight).to be_valid
  end
end
