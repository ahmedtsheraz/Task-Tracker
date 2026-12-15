class Task < ApplicationRecord
  STATUSES = %w[pending in_progress completed].freeze
  SORTABLE_COLUMNS = %w[title status due_date].freeze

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

  def self.sorted_by(column, direction)
    return all unless SORTABLE_COLUMNS.include?(column)

    direction = direction == "desc" ? :desc : :asc
    relation = column == "due_date" ? order(Arel.sql("tasks.due_date IS NULL")) : all
    relation.order(column => direction, id: :asc)
  end

  def self.with_status(status)
    STATUSES.include?(status) ? where(status: status) : all
  end
end
