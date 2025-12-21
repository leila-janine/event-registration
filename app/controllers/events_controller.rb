class EventsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_event, only: [:show, :edit, :update, :destroy]
  before_action :authorize_event, only: [:edit, :update, :destroy]

  def index
    if current_user.admin?
      @upcoming_events = Event.upcoming.includes(:user, :room)
      @past_events = Event.past.includes(:user, :room)
    else
      @upcoming_events = current_user.events.upcoming.includes(:room)
      @past_events = current_user.events.past.includes(:room)
    end
  end

  def show
    @registrations = @event.registrations.order(:created_at)
    @registration = Registration.new
  end

  def new
    @event = current_user.events.build
    @rooms = Room.all
  end

  def create
    @event = current_user.events.build(event_params)
    
    if @event.save
      redirect_to @event, notice: "Event was successfully created."
    else
      @rooms = Room.all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @rooms = Room.all
  end

  def update
    if @event.update(event_params)
      redirect_to @event, notice: "Event was successfully updated."
    else
      @rooms = Room.all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @event.destroy
    redirect_to events_path, notice: "Event was successfully deleted."
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def authorize_event
    unless current_user.admin? || @event.user == current_user
      redirect_to events_path, alert: "You are not authorized to perform this action."
    end
  end

  def event_params
    params.require(:event).permit(:name, :description, :date, :start_time, :end_time, :capacity, :venue, :room_id)
  end
end