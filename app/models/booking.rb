class Booking < ApplicationRecord
  belongs_to :user
  belongs_to :ticket_type

  enum status: {
    pending: 0,
    confirmed: 1,
    expired: 2,
    failed: 3
  }

  validates :idempotency_key, presence: true, uniqueness: true
  validates :status, presence: true

  scope :pending, -> { where(status: :pending) }
  scope :confirmed, -> { where(status: :confirmed) }
  scope :expired, -> { where(status: :expired) }
end

