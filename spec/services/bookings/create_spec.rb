require 'rails_helper'

RSpec.describe Services::Bookings::Create do
  let(:user) { create(:user) }
  let(:event) { create(:event) }
  let(:ticket_type) { create(:ticket_type, event: event, allocation: 10) }
  let(:idempotency_key) { SecureRandom.uuid }

  before do
    Redis.current.flushdb
    # Initialize bitmap
    Services::Inventory::BitmapReserve.initialize_bitmap(
      ticket_type_id: ticket_type.id,
      allocation: ticket_type.allocation
    )
  end

  describe '#call' do
    context 'with valid parameters' do
      it 'creates a booking successfully' do
        service = described_class.new(
          user: user,
          ticket_type_id: ticket_type.id,
          idempotency_key: idempotency_key
        )

        result = service.call

        expect(result[:success]).to be true
        expect(result[:payload]).to be_a(Booking)
        expect(result[:payload].status).to eq('pending')
        expect(result[:payload].user).to eq(user)
        expect(result[:payload].ticket_type).to eq(ticket_type)
      end

      it 'returns cached response on duplicate idempotency key' do
        service = described_class.new(
          user: user,
          ticket_type_id: ticket_type.id,
          idempotency_key: idempotency_key
        )

        # First call
        first_result = service.call
        expect(first_result[:success]).to be true
        expect(first_result[:from_cache]).to be false

        # Second call with same idempotency key
        second_result = service.call
        expect(second_result[:success]).to be true
        expect(second_result[:from_cache]).to be true
        expect(second_result[:payload].id).to eq(first_result[:payload].id)
      end
    end

    context 'when no tickets available' do
      it 'returns error when allocation is exhausted' do
        # Book all available tickets
        ticket_type.allocation.times do |i|
          create(:booking, 
            user: create(:user),
            ticket_type: ticket_type,
            status: :confirmed,
            idempotency_key: SecureRandom.uuid
          )
        end

        service = described_class.new(
          user: user,
          ticket_type_id: ticket_type.id,
          idempotency_key: idempotency_key
        )

        result = service.call

        expect(result[:success]).to be false
        expect(result[:error]).to include("No tickets available")
      end
    end

    context 'race condition test' do
      it 'ensures only one booking succeeds when multiple threads try to book the last ticket' do
        # Set up: Create a ticket type with only 1 ticket available
        single_ticket_type = create(:ticket_type, event: event, allocation: 1)
        
        Services::Inventory::BitmapReserve.initialize_bitmap(
          ticket_type_id: single_ticket_type.id,
          allocation: 1
        )

        # Create 10 threads trying to book the same ticket
        threads = []
        results = []
        mutex = Mutex.new

        10.times do |i|
          threads << Thread.new do
            service = described_class.new(
              user: create(:user),
              ticket_type_id: single_ticket_type.id,
              idempotency_key: SecureRandom.uuid
            )

            result = service.call
            mutex.synchronize do
              results << result
            end
          end
        end

        # Wait for all threads to complete
        threads.each(&:join)

        # Verify: Only one booking should succeed
        successful_bookings = results.select { |r| r[:success] }
        expect(successful_bookings.count).to eq(1)

        # Verify: Only one confirmed booking exists in database
        confirmed_count = Booking.where(
          ticket_type: single_ticket_type,
          status: :pending
        ).count

        expect(confirmed_count).to eq(1)

        # Verify: All other attempts should have failed
        failed_results = results.reject { |r| r[:success] }
        expect(failed_results.count).to eq(9)
        failed_results.each do |result|
          expect(result[:error]).to be_present
        end
      end

      it 'handles concurrent bookings for different seats correctly' do
        # Set up: Create a ticket type with 5 tickets
        multi_ticket_type = create(:ticket_type, event: event, allocation: 5)
        
        Services::Inventory::BitmapReserve.initialize_bitmap(
          ticket_type_id: multi_ticket_type.id,
          allocation: 5
        )

        # Create 5 threads trying to book different tickets
        threads = []
        results = []
        mutex = Mutex.new

        5.times do |i|
          threads << Thread.new do
            service = described_class.new(
              user: create(:user),
              ticket_type_id: multi_ticket_type.id,
              idempotency_key: SecureRandom.uuid
            )

            result = service.call
            mutex.synchronize do
              results << result
            end
          end
        end

        # Wait for all threads to complete
        threads.each(&:join)

        # Verify: All 5 bookings should succeed
        successful_bookings = results.select { |r| r[:success] }
        expect(successful_bookings.count).to eq(5)

        # Verify: All 5 bookings exist in database
        booking_count = Booking.where(
          ticket_type: multi_ticket_type,
          status: :pending
        ).count

        expect(booking_count).to eq(5)
      end
    end
  end
end

