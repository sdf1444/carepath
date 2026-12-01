class ApplicationJob < ActiveJob::Base
  discard_on ActiveRecord::RecordNotFound
  retry_on ActiveRecord::Deadlocked, wait: :polynomially_longer, attempts: 3
end
