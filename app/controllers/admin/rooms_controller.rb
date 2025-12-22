module Admin
  class RoomsController < ApplicationController
    before_action :require_admin
    # ADDED: Find the room before destroying it
    before_action :set_room, only: [ :destroy ]

    def index
      @rooms = Room.all.order(:name)
    end

    def new
      @room = Room.new
    end

    def create
      @room = Room.new(room_params)

      if @room.save
        redirect_to admin_rooms_path, notice: "Room created successfully."
      else
        render :new, status: :unprocessable_entity
      end
    end

    # ADDED: Destroy Action
    def destroy
      if @room.events.any?
        redirect_to admin_rooms_path, alert: "Cannot delete room because it has scheduled events."
      else
        @room.destroy
        redirect_to admin_rooms_path, notice: "Room deleted successfully."
      end
    end

    private

    # ADDED: Helper to find the room
    def set_room
      @room = Room.find(params[:id])
    end

    def room_params
      params.require(:room).permit(:name, :capacity)
    end
  end
end
