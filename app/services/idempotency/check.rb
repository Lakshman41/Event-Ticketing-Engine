# Module C: Idempotency Mechanism
#
# Time Complexity: O(1) - Single Redis GET operation
# Space Complexity: O(K) where K is the number of unique idempotency keys
#
# This service implements idempotency to handle network retries.
# Before processing a booking, we check Redis for the incoming idempotency key.
# If the key exists, we return the cached response immediately (network efficiency).
# If not, we process the request and store the result in Redis with a TTL.

module Services
  module Idempotency
    class Check
      REDIS_KEY_PREFIX = "idempotency"
      DEFAULT_TTL = 1.hour.to_i

      def initialize(idempotency_key:)
        @idempotency_key = idempotency_key
        @redis_key = "#{REDIS_KEY_PREFIX}:#{idempotency_key}"
      end

      # Checks if an idempotency key exists and returns cached response
      # Returns: { found: boolean, cached_response: hash or nil }
      # Time Complexity: O(1)
      def call
        cached_data = Redis.current.get(@redis_key)
        
        if cached_data
          # Key exists - return cached response
          parsed_response = JSON.parse(cached_data)
          { found: true, cached_response: parsed_response }
        else
          # Key doesn't exist - proceed with processing
          { found: false, cached_response: nil }
        end
      rescue Redis::BaseError => e
        Rails.logger.error("Redis error in Idempotency::Check: #{e.message}")
        # On Redis error, allow processing to continue (fail open)
        { found: false, cached_response: nil, error: e.message }
      rescue JSON::ParserError => e
        Rails.logger.error("JSON parse error in Idempotency::Check: #{e.message}")
        { found: false, cached_response: nil, error: e.message }
      end

      # Stores the response for an idempotency key
      # Time Complexity: O(1)
      def self.store(idempotency_key:, response:, ttl: DEFAULT_TTL)
        redis_key = "#{REDIS_KEY_PREFIX}:#{idempotency_key}"
        Redis.current.setex(redis_key, ttl, response.to_json)
        true
      rescue Redis::BaseError => e
        Rails.logger.error("Redis error storing idempotency key: #{e.message}")
        false
      end
    end
  end
end

