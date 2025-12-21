class Room < ApplicationRecord
  has_many :events, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :capacity, presence: true, numericality: { greater_than: 0 }

  def available_on?(date, time, exclude_event_id = nil)
    query = events.where(date: date, time: time)
    query = query.where.not(id: exclude_event_id) if exclude_event_id
    query.none?
  end
end