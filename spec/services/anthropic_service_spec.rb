require 'rails_helper'

RSpec.describe AnthropicService do
  let(:service) { described_class.new }

  describe '#generate' do
    it 'returns text, latency, and token counts', :vcr do
      result = service.generate(
        system_prompt: 'You are a helpful assistant.',
        user_prompt: 'What is 2 + 2?'
      )
      expect(result[:text]).to be_present
      expect(result[:latency_ms]).to be_positive
      expect(result[:input_tokens]).to be_positive
      expect(result[:output_tokens]).to be_positive
    end
  end

  describe '#judge' do
    it 'returns a parsed score between 1 and 10', :vcr do
      result = service.judge(
        original_prompt: 'What is 2 + 2?',
        response: 'The answer is 4.'
      )
      expect(result[:parsed][:score]).to be_between(1, 10)
      expect(result[:parsed][:reasoning]).to be_present
    end
  end

  describe '#compare' do
    it 'picks a winner of A or B', :vcr do
      result = service.compare(
        prompt: 'Explain gravity',
        response_a: 'Gravity is a force.',
        response_b: 'Gravity is the attraction between masses, described by Newtons law.'
      )
      expect(result[:parsed][:winner]).to be_in(%w[A B])
    end
  end
end
