require "test_helper"

class PlansControllerTest < ActionDispatch::IntegrationTest
  setup do
    @location = create_location
    @plan = create_plan(location: @location)
    @user = create_user
  end

  test "show renders plan without auth" do
    get plan_path(@plan)
    assert_response :success
    assert_match @plan.title, response.body
  end

  test "new requires auth" do
    get new_location_plan_path(@location)
    assert_redirected_to new_user_session_path
  end

  test "new renders form when signed in" do
    sign_in @user
    get new_location_plan_path(@location)
    assert_response :success
    assert_match "New Shoot Plan", response.body
  end

  test "create requires auth" do
    post location_plans_path(@location), params: { plan: { video_intent: "cinematic_reel", skill_level: "beginner" } }
    assert_redirected_to new_user_session_path
  end

  test "create enqueues job when signed in" do
    sign_in @user
    assert_enqueued_with(job: GeneratePlanJob) do
      post location_plans_path(@location), params: {
        plan: {
          video_intent: "cinematic_reel",
          vibe: "moody",
          skill_level: "experienced",
          camera_types: ["phone"],
          solo_or_group: "solo",
          time_of_day: "golden_hour"
        }
      }
    end
    assert_redirected_to plan_path(Plan.last)
  end
end
