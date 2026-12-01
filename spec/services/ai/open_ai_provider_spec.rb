require "rails_helper"

RSpec.describe Ai::Provider::OpenAi do
  let(:api_key) { "test-key" }

  around do |example|
    keys = %w[OPENAI_API_KEY CAREPATH_AI_PROVIDER CAREPATH_AI_MODEL CAREPATH_AI_BASE_URL]
    previous = keys.to_h { |key| [key, ENV[key]] }
    ENV["OPENAI_API_KEY"] = api_key
    ENV["CAREPATH_AI_PROVIDER"] = "openai"
    ENV["CAREPATH_AI_MODEL"] = "test-model"
    ENV["CAREPATH_AI_BASE_URL"] = "https://example.test/chat/completions"
    example.run
  ensure
    keys.each { |key| ENV[key] = previous[key] }
  end

  it "returns parsed provider output" do
    http = instance_double(Net::HTTP)
    allow(Net::HTTP).to receive(:new).and_return(http)
    allow(http).to receive(:use_ssl=)
    allow(http).to receive(:open_timeout=)
    allow(http).to receive(:read_timeout=)
    allow(http).to receive(:request).and_return(
      Net::HTTPCreated.new("1.1", "201", "Created").tap do |response|
        allow(response).to receive(:body).and_return({
          choices: [{ message: { content: '{"summary":"Test"}' } }]
        }.to_json)
      end
    )

    result = described_class.new.complete(system: "System", prompt: '{"stage":"review"}')
    expect(result.text).to eq('{"summary":"Test"}')
    expect(result.model).to eq("test-model")
  end

  it "fails clearly when the API key is missing" do
    ENV["OPENAI_API_KEY"] = nil
    expect {
      described_class.new.complete(system: "System", prompt: "{}")
    }.to raise_error(Ai::Provider::Error, "OPENAI_API_KEY is not configured")
  end
end
