require 'rails_helper'

RSpec.describe TicketType, type: :model do
  describe 'associations' do
    it { should belong_to(:event) }
    it { should have_many(:bookings) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:price) }
    it { should validate_presence_of(:allocation) }
    it { should validate_numericality_of(:price).is_greater_than_or_equal_to(0) }
    it { should validate_numericality_of(:allocation).is_greater_than_or_equal_to(0) }
  end

  describe '#available_count' do
    let(:ticket_type) { create(:ticket_type, allocation: 10) }

    it 'returns correct count when no bookings exist' do
      expect(ticket_type.available_count).to eq(10)
    end

    it 'returns correct count when some bookings exist' do
      create_list(:booking, 3, ticket_type: ticket_type, status: :confirmed)
      expect(ticket_type.available_count).to eq(7)
    end

    it 'returns 0 when allocation is exhausted' do
      create_list(:booking, 10, ticket_type: ticket_type, status: :confirmed)
      expect(ticket_type.available_count).to eq(0)
    end
  end
end

