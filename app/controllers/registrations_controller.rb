class RegistrationsController < ApplicationController
  before_action :set_event
  before_action :set_registration, only: [:edit, :update, :destroy]
  before_action :authorize_registration, only: [:edit, :update, :destroy]

  def create
    @registration = @event.registrations.build(registration_params)
    
    if @registration.save
      redirect_to @event, notice: "Registration was successfully created."
    else
      @registrations = @event.registrations.order(:created_at)
      render 'events/show', status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @registration.update(registration_params)
      redirect_to @event, notice: "Registration was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @registration.destroy
    redirect_to @event, notice: "Registration was successfully deleted."
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_registration
    @registration = @event.registrations.find(params[:id])
  end

  def authorize_registration
    unless current_user.admin? || @event.user == current_user
      redirect_to @event, alert: "You are not authorized to perform this action."
    end
  end

  def registration_params
    params.require(:registration).permit(:first_name, :last_name, :email, :age, :phone_number)
  end
end