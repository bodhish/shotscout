require "test_helper"

class LocationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @location = create_location(name: "Fort Kochi Beach Road")
    @plan = create_plan(location: @location)
  end

  test "index renders without auth" do
    get locations_path
    assert_response :success
    assert_select "h1", /ShotScout/
  end

  test "show renders location page without auth" do
    get location_path(@location)
    assert_response :success
    assert_select "h1", @location.name
  end

  test "show displays plans" do
    get location_path(@location)
    assert_response :success
    assert_match @plan.title, response.body
  end
end
