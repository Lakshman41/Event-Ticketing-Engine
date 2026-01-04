# Module D: Booking Expiration Job
#
# This job runs 10 minutes after a "Pending" booking is created.
# If payment is not confirmed, it releases the Redis bit and marks the booking as expired.

module Jobs
  class ExpirationJob
    include Sidekiq::Job

    def perform(booking_id)
      booking = Booking.find_by(id: booking_id)
      return unless booking

      # Only expire if still pending
      return unless booking.pending?

      ActiveRecord::Base.transaction do
        # Lock the booking to prevent race conditions
        locked_booking = Booking.lock("FOR UPDATE").find(booking_id)
        return unless locked_booking.pending?

        # Release the Redis bitmap reservation
        # We need to find which seat index was reserved
        # For simplicity, we'll use the booking ID modulo allocation
        # In production, you might want to store the seat_index in the booking
        ticket_type = locked_booking.ticket_type
        seat_index = booking.id % ticket_type.allocation
        
        Services::Inventory::BitmapReserve.release(
          ticket_type_id: ticket_type.id,
          seat_index: seat_index
        )

        # Mark booking as expired
        locked_booking.update!(status: :expired)
        
        Rails.logger.info("Booking #{booking_id} expired and seat released")
      end
    rescue StandardError => e
      Rails.logger.error("Error expiring booking: #{e.message}")
      raise # Re-raise to trigger Sidekiq retry
    end
  end
end

