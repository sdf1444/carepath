class AiInsight < ApplicationRecord
  belongs_to :patient
  belongs_to :requested_by, class_name: "User"

  enum :status, { pending: 0, completed: 1, failed: 2 }

  validates :kind, :prompt_version, :input_digest, presence: true
  validates :kind, inclusion: { in: %w[case_brief] }
  validates :provider_request_count, :input_tokens, :output_tokens,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :estimated_cost, numericality: { greater_than_or_equal_to: 0 }
  validate :content_shape_for_completed_insight

  scope :older_than, ->(date) { where(created_at: ...date) }

  private

  def content_shape_for_completed_insight
    return unless completed?
    return if content.is_a?(Hash) &&
      content.keys.sort == %w[confidence observations suggested_actions summary].sort &&
      content["summary"].is_a?(String) &&
      content["observations"].is_a?(Array) &&
      content["suggested_actions"].is_a?(Array) &&
      %w[Low Medium High].include?(content["confidence"])

    errors.add(:content, "must contain a valid case brief")
  end
end
