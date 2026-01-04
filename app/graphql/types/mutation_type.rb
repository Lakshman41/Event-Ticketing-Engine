module Types
  class MutationType < Types::BaseObject
    field :create_booking, mutation: Mutations::CreateBooking
    field :confirm_booking, mutation: Mutations::ConfirmBooking
    field :cancel_booking, mutation: Mutations::CancelBooking
  end
end

