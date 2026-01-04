module Types
  class BookingType < Types::BaseObject
    description "A booking"

    field :id, ID, null: false
    field :user, Types::UserType, null: false
    field :ticket_type, Types::TicketTypeType, null: false
    field :status, String, null: false
    field :payment_token, String, null: true
    field :idempotency_key, String, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
  end
end

