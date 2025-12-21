# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# Create 5 rooms
rooms = [
  { name: "Conference Room A", capacity: 50 },
  { name: "Conference Room B", capacity: 30 },
  { name: "Auditorium", capacity: 200 },
  { name: "Meeting Room 1", capacity: 20 },
  { name: "Meeting Room 2", capacity: 20 }
]

rooms.each do |room_attrs|
  Room.find_or_create_by!(name: room_attrs[:name]) do |room|
    room.capacity = room_attrs[:capacity]
  end
end

# Create admin user
User.find_or_create_by!(email: "admin@example.com") do |user|
  user.password = "password123"
  user.password_confirmation = "password123"
  user.first_name = "Admin"
  user.last_name = "User"
  user.role = :admin
end

# Create regular user
User.find_or_create_by!(email: "user@example.com") do |user|
  user.password = "password123"
  user.password_confirmation = "password123"
  user.first_name = "Regular"
  user.last_name = "User"
  user.role = :user
end

puts "Created #{Room.count} rooms"
puts "Created admin user: admin@example.com / password123"
puts "Created regular user: user@example.com / password123"
