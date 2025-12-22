module Admin
  class EventsController < ApplicationController
    before_action :require_admin
    before_action :set_event, only: [:edit, :update, :destroy]

    def index
      # Join tables to avoid "N+1" queries (makes page load faster)
      @events = Event.includes(:room, :user, :organizer).order(date: :asc)
    end

    def new
      @event = Event.new
      @rooms = Room.all
      @users = User.all # Needed for the dropdown
    end

    def create
      @event = current_user.events.build(event_params)
      
      if @event.save
        redirect_to admin_events_path, notice: "Event created successfully."
      else
        @rooms = Room.all
        @users = User.all
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @rooms = Room.all
      @users = User.all # Needed for the dropdown
    end

    def update
      if @event.update(event_params)
        redirect_to admin_events_path, notice: "Event updated successfully."
      else
        @rooms = Room.all
        @users = User.all
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @event.destroy
      redirect_to admin_events_path, notice: "Event deleted."
    end
    
    # NEW: Bulk Delete Action (Keep your existing one)
    def destroy_multiple
      if params[:event_ids].present?
        Event.where(id: params[:event_ids]).destroy_all
        redirect_to admin_events_path, notice: "Selected events deleted."
      else
        redirect_to admin_events_path, alert: "No events selected."
      end
    end

    private

    def set_event
      @event = Event.find(params[:id])
    end

    def event_params
      # CRITICAL: Added :organizer_id to permitted params
      params.require(:event).permit(:name, :description, :date, :start_time, :end_time, :location, :room_id, :capacity, :organizer_id)
    end
  end
end