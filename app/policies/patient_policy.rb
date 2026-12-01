class PatientPolicy < ApplicationPolicy
  def show?
    user.admin? || user.clinical_lead? || record.clinician_id == user.id
  end

  def generate_ai_insight?
    show?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope if user.admin? || user.clinical_lead?

      scope.where(clinician_id: user.id)
    end
  end
end
