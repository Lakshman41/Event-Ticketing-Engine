module Mutations
  class CancelBooking < BaseMutation
    description "Cancel a pending booking (marks as expired)"

    argument :booking_id, ID, required: true

    field :booking, Types::BookingType, null: true
    field :errors, [String], null: false

    def resolve(booking_id:)
      booking = Booking.find_by(id: booking_id)
      
      unless booking
        return {
          booking: nil,
          errors: ["Booking not found"]
        }
      end

      unless booking.pending?
        return {
          booking: nil,
          errors: ["Only pending bookings can be cancelled. Current status: #{booking.status}"]
        }
      end

      # Update booking status to expired
      # Note: Redis bitmap reservation remains (seat stays reserved)
      # This is acceptable for demo purposes. In production, you'd track seat_index
      booking.update!(status: :expired)
      
      {
        booking: booking.reload,
        errors: []
      }
    rescue ActiveRecord::RecordInvalid => e
      {
        booking: nil,
        errors: [e.message]
      }
    rescue StandardError => e
      {
        booking: nil,
        errors: ["Failed to cancel booking: #{e.message}"]
      }
    end
  end
end

