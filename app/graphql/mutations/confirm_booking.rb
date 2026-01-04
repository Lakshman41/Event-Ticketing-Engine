module Mutations
  class ConfirmBooking < BaseMutation
    description "Confirm a pending booking (simulates payment confirmation)"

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
          errors: ["Booking is not pending. Current status: #{booking.status}"]
        }
      end

      booking.update!(status: :confirmed)
      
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
        errors: ["Failed to confirm booking: #{e.message}"]
      }
    end
  end
end

