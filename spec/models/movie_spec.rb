require 'rails_helper'
require 'spec_helper'

RSpec.describe Movie do
  describe 'searching Tmdb by keyword' do
    it 'calls Faraday gem' do
      fake_response = double('faraday_response', body: '{"results":[]}')
      expect(Faraday).to receive(:get).and_return(fake_response)
      Movie.find_in_tmdb('https://cs169.org')
    end

    it 'calls Tmdb with valid API key' do
      Movie.find_in_tmdb({ title: 'hacker', language: 'en' })
    end
  end
end