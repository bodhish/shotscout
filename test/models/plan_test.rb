require "test_helper"

class PlanTest < ActiveSupport::TestCase
  test "requires title" do
    plan = Plan.new(location: create_location, skill_level: "beginner", generation_status: "completed")
    assert_not plan.valid?
    assert_includes plan.errors[:title], "can't be blank"
  end

  test "requires valid skill level" do
    plan = Plan.new(title: "Test", location: create_location, skill_level: "expert", generation_status: "completed")
    assert_not plan.valid?
    assert_includes plan.errors[:skill_level], "is not included in the list"
  end

  test "recalculate_rating computes average" do
    plan = create_plan
    user1 = create_user
    user2 = create_user

    plan.ratings.create!(user: user1, score: 5)
    plan.ratings.create!(user: user2, score: 3)

    plan.recalculate_rating!
    assert_equal 4.0, plan.average_rating.to_f
    assert_equal 2, plan.ratings_count
  end

  test "scopes filter correctly" do
    loc = create_location
    completed = create_plan(location: loc, attrs: { generation_status: "completed", is_public: true })
    pending = create_plan(location: loc, attrs: { generation_status: "pending", is_public: true })
    private_plan = create_plan(location: loc, attrs: { generation_status: "completed", is_public: false })

    assert_includes Plan.completed, completed
    assert_not_includes Plan.completed, pending
    assert_includes Plan.publicly_visible, completed
    assert_not_includes Plan.publicly_visible, private_plan
  end
end
