module Types
  class EventType < Types::BaseObject
    description "An event"

    field :id, ID, null: false
    field :title, String, null: false
    field :start_time, GraphQL::Types::ISO8601DateTime, null: false
    field :end_time, GraphQL::Types::ISO8601DateTime, null: false
    field :total_seats, Integer, null: false
    field :ticket_types, [Types::TicketTypeType], null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
  end
end

