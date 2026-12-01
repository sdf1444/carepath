module Ai
  class Provider
    class Error < StandardError; end

    Result = Data.define(:text, :model, :usage)

    def self.resolve
      case ENV.fetch("CAREPATH_AI_PROVIDER", "deterministic")
      when "openai"
        OpenAi.new
      else
        Deterministic.new
      end
    end
  end
end
