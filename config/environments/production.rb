Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false
  config.force_ssl = ENV["FORCE_SSL"] == "true"
  config.action_dispatch.default_headers["Referrer-Policy"] = "strict-origin-when-cross-origin"
  config.action_dispatch.default_headers["Permissions-Policy"] = "camera=(), microphone=(), geolocation=()"
  config.action_dispatch.default_headers["X-Content-Type-Options"] = "nosniff"
end
