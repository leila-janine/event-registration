module Admin
  class RoomsController < ApplicationController
    before_action :require_admin

    def index
      @rooms = Room.all.order(:name)
    end

    # 1. Action to show the "New Room" form
    def new
      @room = Room.new
    end

    # 2. Action to save the room to the database
    def create
      @room = Room.new(room_params)

      if @room.save
        redirect_to admin_rooms_path, notice: "Room created successfully."
      else
        render :new, status: :unprocessable_entity
      end
    end

    private

    # Define what fields are allowed to be saved
    def room_params
      params.require(:room).permit(:name, :capacity)
    end
  end
end