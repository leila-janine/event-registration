require 'csv'

module Admin
  class RegistrationsController < ApplicationController
    before_action :require_admin

    def index
      @registrations = Registration.includes(:event).order(created_at: :desc)
      
      if params[:search].present?
        @registrations = @registrations.where(
          "first_name ILIKE ? OR last_name ILIKE ? OR email ILIKE ?",
          "%#{params[:search]}%", "%#{params[:search]}%", "%#{params[:search]}%"
        )
      end

      if params[:event_id].present?
        @registrations = @registrations.where(event_id: params[:event_id])
      end
    end

    # 1. NEW ACTION
    def new
      @registration = Registration.new
      @events = Event.order(:name)
    end

    # 2. CREATE ACTION (This was failing because registration_params was missing)
    def create
      @registration = Registration.new(registration_params)
      
      if @registration.save
        redirect_to admin_registrations_path, notice: "Registration created successfully."
      else
        @events = Event.order(:name)
        render :new, status: :unprocessable_entity
      end
    end

    def destroy_multiple
      registration_ids = params[:registration_ids] || []
      
      if registration_ids.any?
        Registration.where(id: registration_ids).destroy_all
        redirect_to admin_registrations_path, notice: "#{registration_ids.count} registration(s) deleted successfully."
      else
        redirect_to admin_registrations_path, alert: "No registrations selected."
      end
    end

    def export
      require 'csv'
      
      @registrations = Registration.includes(:event).order(:created_at)
      
      if params[:event_id].present?
        @registrations = @registrations.where(event_id: params[:event_id])
      end

      respond_to do |format|
        format.csv do
          send_data generate_csv(@registrations), 
                    filename: "registrations-#{Date.today}.csv",
                    type: 'text/csv'
        end
      end
    end

    private # <--- EVERYTHING BELOW THIS LINE IS PRIVATE

    # 3. THIS IS THE MISSING METHOD
    def registration_params
      params.require(:registration).permit(:first_name, :last_name, :email, :phone_number, :age, :event_id)
    end

    def generate_csv(registrations)
      require 'csv'
      
      CSV.generate(headers: true) do |csv|
        csv << ['First Name', 'Last Name', 'Email', 'Phone', 'Age', 'Event', 'Date', 'Start Time', 'End Time']
        
        registrations.each do |registration|
          csv << [
            registration.first_name,
            registration.last_name,
            registration.email,
            registration.phone_number,
            registration.age,
            registration.event.name,
            registration.event.date,
            registration.event.start_time.strftime('%I:%M %p'),
            registration.event.end_time.strftime('%I:%M %p')
          ]
        end
      end
    end
  end
end