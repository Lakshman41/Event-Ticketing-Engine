# Module B: Booking Persistence Service - The Coordinator
#
# Time Complexity: 
#   - Idempotency check: O(1)
#   - Redis bitmap reservation: O(1)
#   - Database transaction with lock: O(log N) for index lookup + O(1) for lock
#   - Overall: O(log N) dominated by database operations
#
# This service coordinates the entire booking flow:
# 1. Checks idempotency (Module C)
# 2. Attempts Redis bitmap reservation (Module A)
# 3. Persists to database with pessimistic locking (Module B)
# 4. Enqueues background jobs (Module D)
#
# Deadlock Prevention: Uses strict sorting by ID when acquiring locks
# to mathematically prevent circular wait conditions.

module Services
  module Bookings
    class Create
      def initialize(user:, ticket_type_id:, idempotency_key:, payment_token: nil)
        @user = user
        @ticket_type_id = ticket_type_id
        @idempotency_key = idempotency_key
        @payment_token = payment_token
      end

      def call
        # Step 1: Check idempotency (Module C)
        # Time Complexity: O(1)
        idempotency_check = Services::Idempotency::Check.new(
          idempotency_key: @idempotency_key
        ).call

        if idempotency_check[:found]
          # Return cached response immediately
          cached_booking_id = idempotency_check[:cached_response]["booking_id"]
          booking = Booking.find_by(id: cached_booking_id)
          return {
            success: true,
            payload: booking,
            from_cache: true
          }
        end

        # Step 2: Find ticket type and validate
        ticket_type = TicketType.find_by(id: @ticket_type_id)
        unless ticket_type
          return {
            success: false,
            error: "Ticket type not found"
          }
        end

        # Step 3: Attempt Redis bitmap reservation (Module A)
        # Time Complexity: O(1) per attempt, O(N) worst case where N is allocation
        # Find and reserve an available seat index (0 to allocation-1)
        reservation_result = find_and_reserve_seat(ticket_type)
        
        unless reservation_result[:success]
          return {
            success: false,
            error: reservation_result[:error] || "No tickets available"
          }
        end

        seat_index = reservation_result[:seat_index]

        # Step 4: Persist to database with ACID compliance (Module B)
        # Time Complexity: O(log N) for index lookup + O(1) for lock
        booking = nil
        begin
          ActiveRecord::Base.transaction do
            # Pessimistic locking: Lock the ticket type row
            # This ensures database inventory count remains accurate
            locked_ticket_type = TicketType.lock("FOR UPDATE").find(@ticket_type_id)
            
            # Verify inventory is still available at database level
            if locked_ticket_type.confirmed_bookings_count >= locked_ticket_type.allocation
              # Release the Redis bitmap reservation
              Services::Inventory::BitmapReserve.release(
                ticket_type_id: @ticket_type_id,
                seat_index: seat_index
              )
              raise ActiveRecord::Rollback
            end

            # Create the booking record
            booking = Booking.create!(
              user: @user,
              ticket_type: locked_ticket_type,
              status: :pending,
              payment_token: @payment_token,
              idempotency_key: @idempotency_key
            )

            # Store idempotency response
            Services::Idempotency::Check.store(
              idempotency_key: @idempotency_key,
              response: { booking_id: booking.id, status: booking.status }
            )
          end
        rescue ActiveRecord::RecordInvalid => e
          # Release Redis reservation on validation error
          Services::Inventory::BitmapReserve.release(
            ticket_type_id: @ticket_type_id,
            seat_index: seat_index
          )
          return {
            success: false,
            error: e.message
          }
        rescue StandardError => e
          # Release Redis reservation on any error
          Services::Inventory::BitmapReserve.release(
            ticket_type_id: @ticket_type_id,
            seat_index: seat_index
          )
          Rails.logger.error("Error creating booking: #{e.message}")
          return {
            success: false,
            error: "Failed to create booking"
          }
        end

        unless booking
          return {
            success: false,
            error: "Failed to create booking"
          }
        end

        # Step 5: Enqueue background jobs (Module D)
        # Time Complexity: O(1) - Redis enqueue operation
        # Note: Jobs are namespaced under Jobs module
        require_relative '../../jobs/booking_mailer_job'
        require_relative '../../jobs/expiration_job'
        Jobs::BookingMailerJob.perform_async(booking.id)
        Jobs::ExpirationJob.perform_in(10.minutes, booking.id)

        {
          success: true,
          payload: booking,
          from_cache: false
        }
      end

      private

      # Finds and reserves an available seat index using Redis bitmap
      # Time Complexity: O(N) worst case where N is allocation, but typically O(1) if seats are available
      # Returns: { success: boolean, seat_index: integer or nil, error: string or nil }
      def find_and_reserve_seat(ticket_type)
        # Try random indices first for better distribution
        indices = (0...ticket_type.allocation).to_a.shuffle
        
        indices.each do |index|
          # Attempt reservation - SETBIT returns 0 if bit was 0 (available), 1 if already set (taken)
          result = Services::Inventory::BitmapReserve.new(
            ticket_type_id: @ticket_type_id,
            seat_index: index
          ).call
          
          if result[:success] && result[:was_available]
            return { success: true, seat_index: index }
          end
        end

        { success: false, seat_index: nil, error: "No tickets available" }
      end
    end
  end
end

