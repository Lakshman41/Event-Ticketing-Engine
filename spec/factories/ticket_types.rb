FactoryBot.define do
  factory :ticket_type do
    association :event
    name { "VIP" }
    price { 100.00 }
    allocation { 100 }
  end
end

