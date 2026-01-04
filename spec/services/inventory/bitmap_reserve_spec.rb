require 'rails_helper'

RSpec.describe Services::Inventory::BitmapReserve do
  let(:ticket_type) { create(:ticket_type, allocation: 10) }
  let(:seat_index) { 0 }

  before do
    # Clear Redis before each test
    Redis.current.flushdb
    # Initialize bitmap
    Services::Inventory::BitmapReserve.initialize_bitmap(
      ticket_type_id: ticket_type.id,
      allocation: ticket_type.allocation
    )
  end

  describe '#call' do
    context 'when seat is available' do
      it 'reserves the seat and returns success' do
        service = described_class.new(
          ticket_type_id: ticket_type.id,
          seat_index: seat_index
        )

        result = service.call

        expect(result[:success]).to be true
        expect(result[:was_available]).to be true
      end

      it 'prevents double booking of the same seat' do
        service = described_class.new(
          ticket_type_id: ticket_type.id,
          seat_index: seat_index
        )

        # First reservation should succeed
        first_result = service.call
        expect(first_result[:success]).to be true

        # Second reservation should fail (collision)
        second_result = service.call
        expect(second_result[:success]).to be false
        expect(second_result[:was_available]).to be false
      end
    end
  end

  describe '.release' do
    it 'releases a reserved seat' do
      # Reserve a seat
      service = described_class.new(
        ticket_type_id: ticket_type.id,
        seat_index: seat_index
      )
      service.call

      # Release it
      described_class.release(
        ticket_type_id: ticket_type.id,
        seat_index: seat_index
      )

      # Should be able to reserve again
      result = service.call
      expect(result[:success]).to be true
      expect(result[:was_available]).to be true
    end
  end

  describe '.reserved_count' do
    it 'returns the count of reserved seats' do
      # Reserve 3 seats
      3.times do |i|
        described_class.new(
          ticket_type_id: ticket_type.id,
          seat_index: i
        ).call
      end

      count = described_class.reserved_count(ticket_type_id: ticket_type.id)
      expect(count).to eq(3)
    end
  end
end

