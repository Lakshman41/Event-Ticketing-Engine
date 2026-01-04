module Types
  class QueryType < Types::BaseObject
    description "The query root of this schema"

    # Add root-level fields here.
    # They will be entry points for queries on your schema.

    field :events, [Types::EventType], null: false, description: "List all events"
    field :event, Types::EventType, null: true, description: "Find an event by ID" do
      argument :id, ID, required: true
    end
    field :bookings, [Types::BookingType], null: false, description: "List all bookings"
    field :booking, Types::BookingType, null: true, description: "Find a booking by ID" do
      argument :id, ID, required: true
    end

    def events
      Event.all
    end

    def event(id:)
      Event.find_by(id: id)
    end

    def bookings
      Booking.all.order(created_at: :desc)
    end

    def booking(id:)
      Booking.find_by(id: id)
    end
  end
end

