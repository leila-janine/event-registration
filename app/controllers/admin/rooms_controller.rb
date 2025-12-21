module Admin
  class RoomsController < ApplicationController
    before_action :require_admin

    def index
      @rooms = Room.all.order(:name)
    end
  end
end