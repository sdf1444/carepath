class User < ApplicationRecord
  has_secure_password
  enum :role, { clinician: 0, clinical_lead: 1, admin: 2 }
  has_many :patients, foreign_key: :clinician_id, dependent: :restrict_with_error
  has_many :requested_ai_insights, class_name: "AiInsight",
    foreign_key: :requested_by_id, dependent: :restrict_with_error, inverse_of: :requested_by
  validates :name, :email, presence: true
  validates :email, uniqueness: true

  before_validation :normalize_email

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
