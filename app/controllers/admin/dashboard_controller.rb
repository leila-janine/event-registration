module Admin
  class DashboardController < ApplicationController
    before_action :require_admin

    def index
      @total_events = Event.count
      @upcoming_events = Event.upcoming.count
      @past_events = Event.past.count
      @total_registrations = Registration.count
      @total_users = User.count
      @total_rooms = Room.count
      
      @recent_events = Event.order(created_at: :desc).limit(5).includes(:user, :room)
      @recent_registrations = Registration.order(created_at: :desc).limit(10).includes(:event)
    end
  end
end