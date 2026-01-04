class TicketType < ApplicationRecord
  belongs_to :event
  has_many :bookings, dependent: :destroy

  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :allocation, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Returns the number of confirmed bookings for this ticket type
  def confirmed_bookings_count
    bookings.where(status: :confirmed).count
  end

  # Returns the number of available tickets
  def available_count
    [allocation - confirmed_bookings_count, 0].max
  end
end

