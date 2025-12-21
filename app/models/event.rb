class Event < ApplicationRecord
  belongs_to :user
  belongs_to :room
  has_many :registrations, dependent: :destroy

  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, length: { maximum: 1000 }, allow_blank: true
  validates :date, presence: true
  validates :time, presence: true
  validates :capacity, presence: true, numericality: { greater_than: 0 }
  validates :venue, presence: true
  validates :room_id, presence: true

  validate :date_cannot_be_in_the_past
  validate :room_availability
  validate :capacity_within_room_limit

  scope :upcoming, -> { where("date >= ?", Date.today).order(:date, :time) }
  scope :past, -> { where("date < ?", Date.today).order(date: :desc, time: :desc) }

  def available_slots
    capacity - registrations.count
  end

  def full?
    registrations.count >= capacity
  end

  def formatted_datetime
    "#{date.strftime('%B %d, %Y')} at #{time.strftime('%I:%M %p')}"
  end

  private

  def date_cannot_be_in_the_past
    if date.present? && date < Date.today
      errors.add(:date, "cannot be in the past")
    end
  end

  def room_availability
    return unless room_id.present? && date.present? && time.present?

    exclude_id = persisted? ? id : nil
    
    unless room.available_on?(date, time, exclude_id)
      errors.add(:base, "This room is already booked for this date and time")
    end
  end

  def capacity_within_room_limit
    if capacity.present? && room.present? && capacity > room.capacity
      errors.add(:capacity, "cannot exceed room capacity of #{room.capacity}")
    end
  end
end