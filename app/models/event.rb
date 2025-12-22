class Event < ApplicationRecord
  belongs_to :room
  belongs_to :user # The creator (Admin)
  # The assigned organizer (The User)
  belongs_to :organizer, class_name: "User", optional: true
  has_many :registrations, dependent: :destroy

  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, length: { maximum: 1000 }, allow_blank: true
  validates :date, presence: true
  validates :start_time, presence: true
  validates :end_time, presence: true
  validates :capacity, presence: true, numericality: { greater_than: 0 }
  validates :venue, presence: true
  validates :room_id, presence: true

  validate :date_cannot_be_in_the_past
  validate :end_time_after_start_time
  validate :room_time_availability
  validate :capacity_within_room_limit

  scope :upcoming, -> { where("date >= ?", Date.today).order(:date, :start_time) }
  scope :past, -> { where("date < ?", Date.today).order(date: :desc, start_time: :desc) }

  def available_slots
    capacity - registrations.count
  end

  def full?
    registrations.count >= capacity
  end

  def formatted_datetime
    "#{date.strftime('%B %d, %Y')} from #{start_time.strftime('%I:%M %p')} to #{end_time.strftime('%I:%M %p')}"
  end

  def time_range
    "#{start_time.strftime('%I:%M %p')} - #{end_time.strftime('%I:%M %p')}"
  end

  private

  def date_cannot_be_in_the_past
    if date.present? && date < Date.today
      errors.add(:date, "cannot be in the past")
    end
  end

  def end_time_after_start_time
    if start_time.present? && end_time.present? && end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end

  def room_time_availability
    return unless room_id.present? && date.present? && start_time.present? && end_time.present?

    exclude_id = persisted? ? id : nil

    conflicting_events = Event.where(room_id: room_id, date: date)
    conflicting_events = conflicting_events.where.not(id: exclude_id) if exclude_id

    conflicting_events.each do |event|
      # Check if times overlap
      if times_overlap?(start_time, end_time, event.start_time, event.end_time)
        errors.add(:base, "This room is already booked from #{event.start_time.strftime('%I:%M %p')} to #{event.end_time.strftime('%I:%M %p')} on this date")
        break
      end
    end
  end

  def times_overlap?(start1, end1, start2, end2)
    # Convert times to comparable format
    start1_mins = time_to_minutes(start1)
    end1_mins = time_to_minutes(end1)
    start2_mins = time_to_minutes(start2)
    end2_mins = time_to_minutes(end2)

    # Check if time ranges overlap
    start1_mins < end2_mins && end1_mins > start2_mins
  end

  def time_to_minutes(time)
    time.hour * 60 + time.min
  end

  def capacity_within_room_limit
    if capacity.present? && room.present? && capacity > room.capacity
      errors.add(:capacity, "cannot exceed room capacity of #{room.capacity}")
    end
  end
end
