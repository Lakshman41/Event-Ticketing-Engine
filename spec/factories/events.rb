FactoryBot.define do
  factory :event do
    title { Faker::Music.band + " Concert" }
    start_time { 1.month.from_now }
    end_time { 1.month.from_now + 3.hours }
    total_seats { 1000 }
  end
end

