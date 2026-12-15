class Task < ApplicationRecord
  STATUSES = %w[pending in_progress completed].freeze

  belongs_to :user
  has_many :comments, dependent: :destroy

  validates :title, presence: true
  validates :status, inclusion: { in: STATUSES }

  def overdue?
    due_date.present? && due_date < Date.current && status != "completed"
  end

  def self.search(query)
    return all if query.blank?

    where("tasks.title LIKE ?", "%#{sanitize_sql_like(query.strip)}%")
  end

  def self.with_status(status)
    STATUSES.include?(status) ? where(status: status) : all
  end
end
