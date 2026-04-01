require "test_helper"

class TagTest < ActiveSupport::TestCase
  test "normalizes name to lowercase" do
    tag = Tag.create!(name: "CINEMATIC")
    assert_equal "cinematic", tag.name
  end

  test "enforces unique name" do
    Tag.create!(name: "cinematic")
    duplicate = Tag.new(name: "cinematic")
    assert_not duplicate.valid?
  end

  test "find_or_create_with_category infers style" do
    tag = Tag.find_or_create_with_category("cinematic")
    assert_equal "style", tag.category
  end

  test "find_or_create_with_category infers subject" do
    tag = Tag.find_or_create_with_category("food")
    assert_equal "subject", tag.category
  end

  test "find_or_create_with_category infers technique" do
    tag = Tag.find_or_create_with_category("timelapse")
    assert_equal "technique", tag.category
  end

  test "unknown tags default to style" do
    tag = Tag.find_or_create_with_category("mysterious")
    assert_equal "style", tag.category
  end
end
