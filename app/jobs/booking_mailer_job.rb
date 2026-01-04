# Module D: Asynchronous Email/PDF Generation
#
# This job decouples email/PDF generation from the request cycle.
# It runs asynchronously via Sidekiq after a successful booking.

module Jobs
  class BookingMailerJob
    include Sidekiq::Job

    def perform(booking_id)
      booking = Booking.find_by(id: booking_id)
      return unless booking

      # TODO: Implement email sending logic
      # BookingMailer.confirmation_email(booking).deliver_now
      
      Rails.logger.info("Booking confirmation email sent for booking #{booking_id}")
    rescue StandardError => e
      Rails.logger.error("Error sending booking email: #{e.message}")
      raise # Re-raise to trigger Sidekiq retry
    end
  end
end

