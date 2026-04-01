require "test_helper"

class RatingTest < ActiveSupport::TestCase
  test "enforces one rating per user per plan" do
    plan = create_plan
    user = create_user

    Rating.create!(plan: plan, user: user, score: 4)
    duplicate = Rating.new(plan: plan, user: user, score: 5)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:user_id], "has already rated this plan"
  end

  test "requires score between 1 and 5" do
    plan = create_plan
    user = create_user

    [0, 6, -1].each do |score|
      rating = Rating.new(plan: plan, user: user, score: score)
      assert_not rating.valid?, "Expected score #{score} to be invalid"
    end

    (1..5).each do |score|
      rating = Rating.new(plan: plan, user: create_user, score: score)
      assert rating.valid?, "Expected score #{score} to be valid"
    end
  end

  test "recalculates plan rating on save" do
    plan = create_plan
    Rating.create!(plan: plan, user: create_user, score: 4)
    plan.reload
    assert_equal 4.0, plan.average_rating.to_f
  end
end
