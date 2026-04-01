class Location < ApplicationRecord
  has_many :plans, dependent: :destroy

  validates :name, presence: true

  scope :with_plans, -> { where("plans_count > 0") }
  scope :by_city, ->(city) { where(city: city) }
  scope :grouped_by_city, -> { order(:city, :name) }

  include PgSearch::Model
  pg_search_scope :search_by_name,
    against: [:name, :city, :state],
    using: { tsearch: { prefix: true } }
end
