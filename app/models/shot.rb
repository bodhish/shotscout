class Shot < ApplicationRecord
  belongs_to :plan
  acts_as_list scope: :plan

  validates :shot_name, presence: true
  validates :position, presence: true, numericality: { only_integer: true, greater_than: 0 }
end
