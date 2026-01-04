require 'rails_helper'

RSpec.describe Services::Idempotency::Check do
  let(:idempotency_key) { SecureRandom.uuid }

  before do
    Redis.current.flushdb
  end

  describe '#call' do
    context 'when key does not exist' do
      it 'returns found: false' do
        service = described_class.new(idempotency_key: idempotency_key)
        result = service.call

        expect(result[:found]).to be false
        expect(result[:cached_response]).to be_nil
      end
    end

    context 'when key exists' do
      it 'returns cached response' do
        cached_response = { booking_id: 123, status: 'pending' }
        Services::Idempotency::Check.store(
          idempotency_key: idempotency_key,
          response: cached_response
        )

        service = described_class.new(idempotency_key: idempotency_key)
        result = service.call

        expect(result[:found]).to be true
        expect(result[:cached_response]).to eq(cached_response)
      end
    end
  end

  describe '.store' do
    it 'stores the response with TTL' do
      response = { booking_id: 456, status: 'confirmed' }
      
      Services::Idempotency::Check.store(
        idempotency_key: idempotency_key,
        response: response,
        ttl: 3600
      )

      service = described_class.new(idempotency_key: idempotency_key)
      result = service.call

      expect(result[:found]).to be true
      expect(result[:cached_response]).to eq(response)
    end
  end
end

