# Module A: O(1) Hot Path - Redis Bitmap Inventory Reservation
#
# Time Complexity: O(1) - Single Redis SETBIT operation
# Space Complexity: O(N) where N is the total number of seats/tickets
#
# This service uses Redis bitmaps to achieve constant-time inventory checks.
# Each seat/ticket is mapped to a specific bit index in a Redis key.
# The SETBIT command atomically sets a bit and returns the previous value:
# - Returns 0 if the seat was free (now booked)
# - Returns 1 if the seat was already taken (collision detected)
#
# This bypasses SQL database for the initial inventory check, achieving
# O(1) time complexity on the hot path.

module Services
  module Inventory
    class BitmapReserve
      REDIS_KEY_PREFIX = "event:ticket_type"

      def initialize(ticket_type_id:, seat_index:)
        @ticket_type_id = ticket_type_id
        @seat_index = seat_index
        @redis_key = "#{REDIS_KEY_PREFIX}:#{ticket_type_id}:seats"
      end

      # Attempts to reserve a seat using Redis SETBIT
      # Returns: { success: boolean, was_available: boolean }
      # Time Complexity: O(1)
      def call
        # SETBIT returns the previous value of the bit
        # 0 = was free (now reserved), 1 = was already taken
        previous_value = Redis.current.setbit(@redis_key, @seat_index, 1)

        if previous_value == 0
          # Seat was available and is now reserved
          { success: true, was_available: true }
        else
          # Seat was already taken (collision detected)
          { success: false, was_available: false }
        end
      rescue Redis::BaseError => e
        Rails.logger.error("Redis error in BitmapReserve: #{e.message}")
        { success: false, was_available: false, error: e.message }
      end

      # Releases a reserved seat by setting the bit back to 0
      # Time Complexity: O(1)
      def self.release(ticket_type_id:, seat_index:)
        redis_key = "#{REDIS_KEY_PREFIX}:#{ticket_type_id}:seats"
        Redis.current.setbit(redis_key, seat_index, 0)
      rescue Redis::BaseError => e
        Rails.logger.error("Redis error releasing seat: #{e.message}")
        false
      end

      # Gets the count of reserved seats (bits set to 1)
      # Time Complexity: O(N) where N is the number of bits, but Redis optimizes this
      def self.reserved_count(ticket_type_id:)
        redis_key = "#{REDIS_KEY_PREFIX}:#{ticket_type_id}:seats"
        Redis.current.bitcount(redis_key)
      rescue Redis::BaseError => e
        Rails.logger.error("Redis error getting reserved count: #{e.message}")
        0
      end

      # Initializes the bitmap for a ticket type (sets all bits to 0)
      # This should be called when a ticket type is created
      # Time Complexity: O(N) where N is allocation, but only called once during setup
      def self.initialize_bitmap(ticket_type_id:, allocation:)
        redis_key = "#{REDIS_KEY_PREFIX}:#{ticket_type_id}:seats"
        # Clear any existing bitmap
        Redis.current.del(redis_key)
        # The bitmap will be created on first SETBIT call
        true
      rescue Redis::BaseError => e
        Rails.logger.error("Redis error initializing bitmap: #{e.message}")
        false
      end
    end
  end
end

