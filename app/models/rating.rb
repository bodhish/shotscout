class Rating < ApplicationRecord
  belongs_to :plan
  belongs_to :user

  validates :score, presence: true, inclusion: { in: 1..5 }
  validates :user_id, uniqueness: { scope: :plan_id, message: "has already rated this plan" }

  after_save :recalculate_plan_rating
  after_destroy :recalculate_plan_rating

  private

  def recalculate_plan_rating
    plan.recalculate_rating!
  end
end
