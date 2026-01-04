module Mutations
  class CreateBooking < BaseMutation
    description "Create a new booking for a ticket type"

    argument :ticket_type_id, ID, required: true
    argument :idempotency_key, String, required: true
    argument :payment_token, String, required: false

    field :booking, Types::BookingType, null: true
    field :errors, [String], null: false

    def resolve(ticket_type_id:, idempotency_key:, payment_token: nil)
      # Get current user from context (to be implemented with authentication)
      user = context[:current_user]
      
      unless user
        return {
          booking: nil,
          errors: ["Authentication required"]
        }
      end

      # Explicitly require service classes to ensure they're loaded
      require_relative '../../services/bookings/create'
      require_relative '../../services/idempotency/check'
      require_relative '../../services/inventory/bitmap_reserve'
      
      # Call the service object to handle business logic
      result = Services::Bookings::Create.new(
        user: user,
        ticket_type_id: ticket_type_id,
        idempotency_key: idempotency_key,
        payment_token: payment_token
      ).call

      if result[:success]
        {
          booking: result[:payload],
          errors: []
        }
      else
        {
          booking: nil,
          errors: [result[:error]]
        }
      end
    end
  end
end

