ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

class ActiveSupport::TestCase
  parallelize(workers: :number_of_processors)

  def create_user(attrs = {})
    User.create!({
      username: "testuser#{User.count + 1}",
      email: "test#{User.count + 1}@example.com",
      password: "password123",
      skill_level: "intermediate"
    }.merge(attrs))
  end

  def create_location(attrs = {})
    Location.create!({
      name: "Test Location #{Location.count + 1}",
      city: "Kochi",
      state: "Kerala",
      country: "India",
      latitude: 9.9658,
      longitude: 76.2426,
      place_types: ["beach", "waterfront"]
    }.merge(attrs))
  end

  def create_plan(location: nil, user: nil, attrs: {})
    loc = location || create_location
    usr = user || create_user
    Plan.create!({
      location: loc,
      user: usr,
      title: "Test Plan #{Plan.count + 1}",
      skill_level: "intermediate",
      generation_status: "completed",
      total_duration_seconds: 60,
      is_public: true
    }.merge(attrs))
  end
end

class ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
end
