class RegistrationsController < ApplicationController
  before_action :set_event
  before_action :set_registration, only: [:edit, :update, :destroy]
  before_action :authorize_registration, only: [:edit, :update, :destroy]

  def create
    @registration = @event.registrations.build(registration_params)

    # Logic: If a logged-in user registers THEMSELVES, link their account.
    # If an Admin/Organizer adds a "Guest" (different email), do NOT link the admin's account.
    if user_signed_in? && @registration.email == current_user.email
      @registration.user = current_user
    end

    if @registration.save
      redirect_to @event, notice: "Registration was successfully added."
    else
      redirect_to @event, alert: "Failed to add registration: #{@registration.errors.full_messages.join(', ')}"
    end
  end

  def edit
  end

  def update
    if @registration.update(registration_params)
      redirect_to @event, notice: "Registration updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @registration.destroy
    redirect_to @event, notice: "Registration removed."
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_registration
    @registration = @event.registrations.find(params[:id])
  end

  # --- PERMISSIONS CHECK ---
  def authorize_registration
    # Allowed if: User is Admin OR User is the Creator OR User is the Organizer
    unless current_user.admin? || @event.user == current_user || @event.organizer == current_user
      redirect_to @event, alert: "You are not authorized to perform this action."
    end
  end

  def registration_params
    params.require(:registration).permit(:first_name, :last_name, :email, :age, :phone_number)
  end
end