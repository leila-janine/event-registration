module Admin
  class DashboardController < ApplicationController
    before_action :require_admin

    def index
      @total_events = Event.count
      @total_registrations = Registration.count
      @total_users = User.count
      potential_events = Event.where("date >= ?", Date.current)
      upcoming_list = potential_events.select do |event|
        if event.date > Date.current
          true # If the date is in the future, it is definitely upcoming
        elsif event.date == Date.current
          event_datetime = event.start_time.change(year: event.date.year, month: event.date.month, day: event.date.day)
          event_datetime > Time.current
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