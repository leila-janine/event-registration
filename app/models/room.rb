class Room < ApplicationRecord
  has_many :events, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :capacity, presence: true, numericality: { greater_than: 0 }

  def available_on?(date, start_time, end_time, exclude_event_id = nil)
    query = events.where(date: date)
    query = query.where.not(id: exclude_event_id) if exclude_event_id
    
    query.none? do |event|
      times_overlap?(start_time, end_time, event.start_time, event.end_time)
    end
  end

  private

  def times_overlap?(start1, end1, start2, end2)
    start1_mins = time_to_minutes(start1)
    end1_mins = time_to_minutes(end1)
    start2_mins = time_to_minutes(start2)
    end2_mins = time_to_minutes(end2)
    
    start1_mins < end2_mins && end1_mins > start2_mins
  end

  def time_to_minutes(time)
    time.hour * 60 + time.min
  end
end