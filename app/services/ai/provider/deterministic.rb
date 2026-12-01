module Ai
  class Provider
    class Deterministic
      def complete(system:, prompt:)
        context = JSON.parse(prompt)
        Result.new(
          text: JSON.generate(
            summary: "Synthetic case brief for #{context.fetch("patient_reference")} at #{context.fetch("stage")} stage.",
            observations: [
              "Latest recorded outcome: #{context.fetch("outcomes").last&.fetch("label", nil) || "none"}.",
              "The current next action is #{context.fetch("next_action") || "not specified"}."
            ],
            suggested_actions: [
              "Review the current outcome history and confirm the documented next action.",
              "Ask the assigned clinician to verify whether the current stage is appropriate."
            ],
            confidence: "Low"
          ),
          model: "carepath-deterministic-v1",
          usage: { input_tokens: 0, output_tokens: 0, cost: 0 }
        )
      rescue KeyError, JSON::ParserError
        raise Error, "Could not build a valid deterministic AI brief"
      end
    end
  end
end
