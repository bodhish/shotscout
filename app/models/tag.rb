class Tag < ApplicationRecord
  has_many :plan_tags, dependent: :destroy
  has_many :plans, through: :plan_tags

  validates :name, presence: true, uniqueness: true

  before_save :normalize_name

  CATEGORY_MAP = {
    "style" => %w[cinematic documentary vlog raw moody energetic warm dramatic minimal],
    "subject" => %w[food architecture people nature street ceremony heritage water wildlife],
    "technique" => %w[timelapse slow-mo tracking handheld static aerial panning dolly rack-focus],
    "duration" => %w[15s 30s 60s 90s],
    "difficulty" => %w[beginner-friendly intermediate advanced]
  }.freeze

  def self.find_or_create_with_category(name)
    tag = find_or_create_by(name: name.downcase.strip)
    if tag.category.blank?
      category = CATEGORY_MAP.find { |_, tags| tags.include?(tag.name) }&.first || "style"
      tag.update(category: category)
    end
    tag
  end

  private

  def normalize_name
    self.name = name.downcase.strip if name.present?
  end
end
