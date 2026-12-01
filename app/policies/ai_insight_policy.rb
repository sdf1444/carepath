class AiInsightPolicy < ApplicationPolicy
  def show?
    PatientPolicy.new(user, record.patient).show?
  end
end
