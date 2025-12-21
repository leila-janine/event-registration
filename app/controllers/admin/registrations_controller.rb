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

    private

    def generate_csv(registrations)
      CSV.generate(headers: true) do |csv|
        csv << ['First Name', 'Last Name', 'Email', 'Phone', 'Age', 'Event', 'Date', 'Time']
        
        registrations.each do |registration|
          csv << [
            registration.first_name,
            registration.last_name,
            registration.email,
            registration.phone_number,
            registration.age,
            registration.event.name,
            registration.event.date,
            registration.event.time
          ]
        end
      end
    end
  end
end