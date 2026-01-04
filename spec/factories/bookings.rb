FactoryBot.define do
  factory :booking do
    association :user
    association :ticket_type
    status { :pending }
    idempotency_key { SecureRandom.uuid }
    payment_token { SecureRandom.hex(16) }
  end
end

