class Plan < ApplicationRecord
  belongs_to :location, counter_cache: true
  belongs_to :user, optional: true
  belongs_to :forked_from, class_name: "Plan", optional: true

  has_many :shots, -> { order(:position) }, dependent: :destroy
  has_many :plan_tags, dependent: :destroy
  has_many :tags, through: :plan_tags
  has_many :ratings, dependent: :destroy
  has_many :shoot_sessions, dependent: :destroy

  validates :title, presence: true
  validates :skill_level, presence: true, inclusion: { in: %w[beginner intermediate experienced] }
  validates :generation_status, inclusion: { in: %w[pending generating completed failed] }
  validates :average_rating, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 5 }

  scope :completed, -> { where(generation_status: "completed") }
  scope :publicly_visible, -> { where(is_public: true) }
  scope :by_rating, -> { order(average_rating: :desc) }

  def recalculate_rating!
    avg = ratings.average(:score) || 0.0
    update_columns(average_rating: avg.round(2), ratings_count: ratings.count)
  end
end
