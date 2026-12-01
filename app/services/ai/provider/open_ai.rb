require "json"
require "net/http"
require "uri"

module Ai
  class Provider
    class OpenAi
      TIMEOUT_SECONDS = 20
      MAX_ATTEMPTS = 2
      MAX_RESPONSE_BYTES = 1.megabyte

      def complete(system:, prompt:)
        api_key = ENV["OPENAI_API_KEY"]
        raise Error, "OPENAI_API_KEY is not configured" if api_key.blank?

        uri = URI.parse(ENV.fetch("CAREPATH_AI_BASE_URL", "https://api.openai.com/v1/chat/completions"))
        payload = {
          model: ENV.fetch("CAREPATH_AI_MODEL", "gpt-4o-mini"),
          temperature: 0.2,
          response_format: { type: "json_object" },
          messages: [
            { role: "system", content: system },
            { role: "user", content: prompt }
          ]
        }

        response = perform_request(uri, payload, api_key)
        body = JSON.parse(response.body)
        text = body.dig("choices", 0, "message", "content")
        raise Error, "Provider returned no completion" if text.blank?

        usage = body["usage"].is_a?(Hash) ? body["usage"] : {}
        Result.new(
          text:,
          model: payload[:model],
          usage: {
            input_tokens: usage["prompt_tokens"].to_i,
            output_tokens: usage["completion_tokens"].to_i,
            cost: estimated_cost(usage["prompt_tokens"].to_i, usage["completion_tokens"].to_i)
          }
        )
      rescue JSON::ParserError
        raise Error, "Provider returned invalid JSON"
      rescue Net::OpenTimeout, Net::ReadTimeout
        raise Error, "Provider timed out"
      rescue URI::InvalidURIError
        raise Error, "AI provider base URL is invalid"
      end

      private

      def estimated_cost(input_tokens, output_tokens)
        input_cost = input_tokens * ENV.fetch("CAREPATH_AI_INPUT_COST_PER_TOKEN", "0").to_d
        output_cost = output_tokens * ENV.fetch("CAREPATH_AI_OUTPUT_COST_PER_TOKEN", "0").to_d
        input_cost + output_cost
      end

      def perform_request(uri, payload, api_key)
        MAX_ATTEMPTS.times do |attempt|
          http = Net::HTTP.new(uri.host, uri.port)
          http.use_ssl = uri.scheme == "https"
          http.open_timeout = TIMEOUT_SECONDS
          http.read_timeout = TIMEOUT_SECONDS

          request = Net::HTTP::Post.new(uri.request_uri)
          request["Authorization"] = "Bearer #{api_key}"
          request["Content-Type"] = "application/json"
          request.body = JSON.generate(payload)

          response = http.request(request)
          if response.body.to_s.bytesize > MAX_RESPONSE_BYTES
            raise Error, "Provider returned an oversized response"
          end
          return response if response.is_a?(Net::HTTPSuccess)

          status = response.code.to_i
          retryable = status == 429 || status.between?(500, 599)
          raise Error, "Provider request failed (#{response.code})" unless retryable && attempt < MAX_ATTEMPTS - 1
        rescue EOFError, Errno::ECONNRESET
          raise Error, "Provider connection failed" if attempt == MAX_ATTEMPTS - 1
        end

        raise Error, "Provider request failed after retries"
      end
    end
  end
end
