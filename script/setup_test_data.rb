#!/usr/bin/env ruby
# Script to create test data for GraphQL testing
# Usage: bundle exec ruby script/setup_test_data.rb

require_relative '../config/environment'

puts "=== Creating Test Data ===\n\n"

# Create user
user = User.find_or_create_by!(email: "test@example.com") do |u|
  u.password = "password123"
  u.password_confirmation = "password123"
end
puts "✓ User created: #{user.email} (ID: #{user.id})"

# Create event
event = Event.find_or_create_by!(title: "Summer Concert 2024") do |e|
  e.start_time = 1.month.from_now
  e.end_time = 1.month.from_now + 3.hours
  e.total_seats = 1000
end
puts "✓ Event created: #{event.title} (ID: #{event.id})"

# Create ticket types
vip = TicketType.find_or_create_by!(event: event, name: "VIP") do |tt|
  tt.price = 150.00
  tt.allocation = 100
end
puts "✓ Ticket Type created: #{vip.name} (ID: #{vip.id}, Allocation: #{vip.allocation})"

general = TicketType.find_or_create_by!(event: event, name: "General Admission") do |tt|
  tt.price = 50.00
  tt.allocation = 900
end
puts "✓ Ticket Type created: #{general.name} (ID: #{general.id}, Allocation: #{general.allocation})"

# Initialize Redis bitmaps
# Load the service class directly
require_relative '../app/services/inventory/bitmap_reserve'
Services::Inventory::BitmapReserve.initialize_bitmap(
  ticket_type_id: vip.id,
  allocation: vip.allocation
)
puts "✓ Redis bitmap initialized for VIP tickets"

Services::Inventory::BitmapReserve.initialize_bitmap(
  ticket_type_id: general.id,
  allocation: general.allocation
)
puts "✓ Redis bitmap initialized for General Admission tickets"

puts "\n=== Test Data Ready! ==="
puts "\nUse these IDs in GraphQL:"
puts "  Event ID: #{event.id}"
puts "  VIP Ticket Type ID: #{vip.id}"
puts "  General Ticket Type ID: #{general.id}"
puts "\nTest Query (copy to GraphiQL):"
puts <<~GRAPHQL
  query {
    events {
      id
      title
      ticketTypes {
        id
        name
        price
        allocation
        availableCount
      }
    }
  }
GRAPHQL

puts "\nTest Mutation (copy to GraphiQL):"
puts <<~GRAPHQL
  mutation {
    createBooking(
      ticketTypeId: "#{vip.id}"
      idempotencyKey: "test-001"
    ) {
      booking {
        id
        status
        idempotencyKey
        ticketType {
          name
          price
        }
      }
      errors
    }
  }
GRAPHQL

puts "\n✓ Done! Now test in GraphiQL: http://localhost:3000/graphiql"

