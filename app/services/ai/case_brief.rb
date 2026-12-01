require "digest"

module Ai
  class CaseBrief
    PROMPT_VERSION = "carepath-case-brief-v1"

    SYSTEM_PROMPT = <<~TEXT.freeze
      You are a clinical workflow assistant for a demonstration application.
      Use only the supplied synthetic care-coordination data.
      Summarize, do not diagnose, prescribe, or decide eligibility.
      Return a JSON object with exactly these keys: summary, observations,
      suggested_actions, confidence. observations and suggested_actions must be arrays of strings.
      confidence must be one of Low, Medium, or High.
      Never tell a clinician to delay urgent care or replace clinical judgment.
    TEXT

    def initialize(insight:)
      @insight = insight
    end

    def call
      return insight unless insight.pending?

      started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      patient = insight.patient
      context = build_context(patient)
      insight.update!(input_digest: Digest::SHA256.hexdigest(JSON.generate(context)))

      result = Provider.resolve.complete(system: SYSTEM_PROMPT, prompt: JSON.generate(context))
      content = validate_content!(JSON.parse(result.text))
      usage = result.usage || {}
      insight.update!(
        status: :completed,
        content:,
        model: result.model,
        provider_request_count: result.usage ? 1 : 0,
        input_tokens: usage.fetch(:input_tokens, 0),
        output_tokens: usage.fetch(:output_tokens, 0),
        estimated_cost: usage.fetch(:cost, 0)
      )
      instrument(:completed, started_at:, model: result.model)
      insight
    rescue StandardError => e
      Rails.logger.error("carepath.ai.failed insight_id=#{insight.id} error_class=#{e.class}")
      instrument(:failed, started_at:, model: nil, error_class: e.class.name) if started_at
      insight.update!(status: :failed, error_message: safe_error_message(e))
      insight
    end

    private

    attr_reader :insight

    def build_context(patient)
      {
        patient_reference: patient.reference,
        stage: patient.stage,
        next_action: patient.next_action,
        next_action_on: patient.next_action_on&.iso8601,
        outcomes: patient.outcomes.order(recorded_on: :desc).limit(10).map do |outcome|
          { label: outcome.label, score: outcome.score, recorded_on: outcome.recorded_on.iso8601 }
        end,
        recent_transitions: patient.care_transitions.order(created_at: :desc).limit(5).map do |transition|
          { from: transition.from_stage, to: transition.to_stage, reason: transition.reason }
        end
      }
    end

    def validate_content!(content)
      observations = content.is_a?(Hash) ? content["observations"] : nil
      actions = content.is_a?(Hash) ? content["suggested_actions"] : nil
      if observations.is_a?(Array) && observations.join.length > 4_000
        raise Provider::Error, "Provider observations exceeded the allowed response size"
      end
      if actions.is_a?(Array) && actions.join.length > 4_000
        raise Provider::Error, "Provider suggested actions exceeded the allowed response size"
      end

      return content if content.is_a?(Hash) &&
        content.keys.sort == %w[confidence observations suggested_actions summary].sort &&
        content["summary"].is_a?(String) &&
        content["summary"].length <= 2_000 &&
        content["observations"].is_a?(Array) &&
        content["suggested_actions"].is_a?(Array) &&
        %w[Low Medium High].include?(content["confidence"])

      raise Provider::Error, "Provider response did not match the required schema"
    end

    def instrument(status, started_at:, model:, error_class: nil)
      duration_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at) * 1_000).round
      ActiveSupport::Notifications.instrument(
        "carepath.ai",
        insight_id: insight.id,
        patient_id: insight.patient_id,
        status:,
        model:,
        prompt_version: insight.prompt_version,
        duration_ms:,
        error_class:
      )
    end

    def safe_error_message(error)
      case error
      when Provider::Error
        error.message.to_s.first(500)
      else
        "The case brief could not be generated."
      end
    end
  end
end
