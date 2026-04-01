class ShootSession < ApplicationRecord
  belongs_to :plan, counter_cache: :shoots_count
  belongs_to :user

  validates :started_at, presence: true
end
