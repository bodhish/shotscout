class Rack::Attack
  # Throttle plan generation: 5 per day per user
  throttle("plan_generation/user", limit: 5, period: 24.hours) do |req|
    if req.path.match?(%r{/locations/\d+/plans}) && req.post?
      req.env["warden"]&.user&.id
    end
  end

  # Throttle plan generation: 20 per day per IP
  throttle("plan_generation/ip", limit: 20, period: 24.hours) do |req|
    if req.path.match?(%r{/locations/\d+/plans}) && req.post?
      req.ip
    end
  end

  # Custom response for throttled requests
  self.throttled_responder = lambda do |req|
    [429, { "Content-Type" => "text/html" }, ["You've hit the generation limit. Come back tomorrow!"]]
  end
end
