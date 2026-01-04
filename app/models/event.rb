class Event < ApplicationRecord
  has_many :ticket_types, dependent: :destroy
  has_many :bookings, through: :ticket_types

  validates :title, presence: true
  validates :start_time, presence: true
  validates :end_time, presence: true
  validates :total_seats, presence: true, numericality: { greater_than_or_equal_to: 0 }

  validate :end_time_after_start_time

  private

  def end_time_after_start_time
    return unless start_time && end_time

    errors.add(:end_time, "must be after start time") if end_time <= start_time
  end
end

