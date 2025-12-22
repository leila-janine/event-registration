class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    # 1. Events the user is attending (Registered)
    @registered_events = current_user.registrations.map(&:event)

    # 2. Events the user is managing (Organizer)
    @organized_events = current_user.organized_events
  end
end