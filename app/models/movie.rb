require 'json'
require 'uri'

class Movie < ApplicationRecord
  def self.all_ratings
    %w[G PG PG-13 R]
  end

  SORTABLE_COLUMNS = %w[id title release_date].freeze

  def self.with_ratings(ratings, sort_by)
    sort_by = 'id' unless SORTABLE_COLUMNS.include?(sort_by.to_s)
    sort_by = sort_by.to_sym
    if ratings.nil?
      all.order sort_by
    else
      where(rating: ratings.map(&:upcase)).order sort_by
    end
  end

  def self.find_in_tmdb(search_terms)
    if search_terms.is_a?(Hash)
      title = search_terms[:title].to_s
      year = search_terms[:release_year].to_s
      language = search_terms[:language].to_s

      api_key = ENV['TMDB_API_KEY'].to_s
      query_params = { api_key: api_key, query: title }
      query_params[:year] = year unless year.empty?
      query_params[:language] = language unless language.empty? || language == 'all'

      query_string = URI.encode_www_form(query_params)
      url = "https://api.themoviedb.org/3/search/movie?#{query_string}"
    else
      url = search_terms.to_s
    end

    response = Faraday.get(url)
    begin
      parsed = JSON.parse(response.body)
    rescue JSON::ParserError
      parsed = {}
    end
    results = parsed['results'] || []
    results.map do |r|
      {
        'title' => r['title'] || r['original_title'],
        'rating' => 'R',
        'release_date' => r['release_date'],
        'overview' => r['overview'],
        'tmdb_id' => r['id']
      }
    end
  end
end