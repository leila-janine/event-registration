module Admin
  class EventsController < ApplicationController
    before_action :require_admin

    def index
      @events = Event.includes(:user, :room, :registrations).order(date: :desc, start_time: :desc)
      
      if params[:search].present?
        @events = @events.where("name ILIKE ? OR venue ILIKE ?", "%#{params[:search]}%", "%#{params[:search]}%")
      end

      if params[:date].present?
        @events = @events.where(date: params[:date])
      end
    end

    def destroy_multiple
      event_ids = params[:event_ids] || []
      
      if event_ids.any?
        Event.where(id: event_ids).destroy_all
        redirect_to admin_events_path, notice: "#{event_ids.count} event(s) deleted successfully."
      else
        redirect_to admin_events_path, alert: "No events selected."
      end
    end
  end
end