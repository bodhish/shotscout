require "test_helper"

class PlanSchemaValidatorTest < ActiveSupport::TestCase
  def valid_data
    {
      "title" => "Test Plan",
      "story_theme" => "A theme",
      "hook" => "A hook",
      "total_duration_seconds" => 60,
      "tags" => ["cinematic", "moody"],
      "caption" => "A caption",
      "shots" => (1..6).map do |i|
        {
          "position" => i,
          "shot_name" => "Shot #{i}",
          "framing" => "Wide",
          "camera_movement" => "Static",
          "duration_seconds" => 10
        }
      end
    }
  end

  test "valid data passes" do
    assert_nothing_raised { PlanSchemaValidator.validate!(valid_data) }
  end

  test "missing title fails" do
    data = valid_data.except("title")
    assert_raises(PlanSchemaValidator::ValidationError) { PlanSchemaValidator.validate!(data) }
  end

  test "too few shots fails" do
    data = valid_data.merge("shots" => valid_data["shots"].first(2))
    error = assert_raises(PlanSchemaValidator::ValidationError) { PlanSchemaValidator.validate!(data) }
    assert_match(/4-12 shots/, error.message)
  end

  test "too many shots fails" do
    data = valid_data.merge("shots" => (1..15).map { |i| valid_data["shots"].first.merge("position" => i) })
    error = assert_raises(PlanSchemaValidator::ValidationError) { PlanSchemaValidator.validate!(data) }
    assert_match(/4-12 shots/, error.message)
  end

  test "duration out of range fails" do
    data = valid_data.merge("total_duration_seconds" => 200)
    error = assert_raises(PlanSchemaValidator::ValidationError) { PlanSchemaValidator.validate!(data) }
    assert_match(/30-120/, error.message)
  end

  test "empty tags fails" do
    data = valid_data.merge("tags" => [])
    assert_raises(PlanSchemaValidator::ValidationError) { PlanSchemaValidator.validate!(data) }
  end

  test "shot missing required field fails" do
    data = valid_data
    data["shots"][0] = data["shots"][0].except("shot_name")
    error = assert_raises(PlanSchemaValidator::ValidationError) { PlanSchemaValidator.validate!(data) }
    assert_match(/Shot 1 missing/, error.message)
  end
end
