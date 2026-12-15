class Task < ApplicationRecord
  STATUSES = %w[pending in_progress completed].freeze

  belongs_to :user
  has_many :comments, dependent: :destroy

  validates :title, presence: true
  validates :status, inclusion: { in: STATUSES }
end