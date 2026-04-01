require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "requires username" do
    user = User.new(email: "test@example.com", password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:username], "can't be blank"
  end

  test "requires unique username" do
    create_user(username: "taken")
    user = User.new(username: "taken", email: "other@example.com", password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:username], "has already been taken"
  end

  test "validates skill_level inclusion" do
    user = User.new(username: "testexpert", email: "expert@test.com", password: "password123", skill_level: "expert")
    assert_not user.valid?
    assert_includes user.errors[:skill_level], "is not included in the list"
  end

  test "accepts valid skill levels" do
    %w[beginner intermediate experienced].each do |level|
      user = create_user(skill_level: level)
      assert user.valid?, "Expected #{level} to be valid"
    end
  end
end
