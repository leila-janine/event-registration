module Admin
  class DashboardController < ApplicationController
    before_action :require_admin

    def index
      @total_events = Event.count
      @total_registrations = Registration.count
      @total_users = User.count

      # 1. Fetch potential events (Today or Future Dates)
      potential_events = Event.where("date >= ?", Date.current)

      # 2. Filter strictly based on Time
      upcoming_list = potential_events.select do |event|
        if event.date > Date.current
          true # If date is in the future (tomorrow+), it is definitely upcoming
        elsif event.date == Date.current
          # It is TODAY. Check the specific start time.
          # We construct a full Time object using the Event's Date + Event's Start Time
          event_start = event.start_time.change(
            year: event.date.year,
            month: event.date.month,
            day: event.date.day
          )

          # Returns true if Start Time is in the future.
          # Returns false if Start Time is NOW or in the PAST.
          event_start > Time.current
        else
          false
        end
      end

      @upcoming_count = upcoming_list.count
      
      @recent_events = Event.order(created_at: :desc).limit(5)
      @recent_registrations = Registration.order(created_at: :desc).limit(5)
    end
  end
end