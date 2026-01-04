module Types
  class TicketTypeType < Types::BaseObject
    description "A ticket type for an event"

    field :id, ID, null: false
    field :name, String, null: false
    field :price, Float, null: false
    field :allocation, Integer, null: false
    field :available_count, Integer, null: false
    field :event, Types::EventType, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
  end
end

