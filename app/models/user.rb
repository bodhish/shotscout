class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :plans, dependent: :nullify
  has_many :ratings, dependent: :destroy
  has_many :shoot_sessions, dependent: :destroy

  validates :username, presence: true, uniqueness: true, length: { maximum: 30 }
  validates :skill_level, inclusion: { in: %w[beginner intermediate experienced] }, allow_nil: true
end
