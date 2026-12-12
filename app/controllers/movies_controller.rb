class MoviesController < ApplicationController
  ALLOWED_SORTS = %w[id title release_date].freeze

  before_action :force_index_redirect, only: [:index]

  def show
    id = params[:id] # retrieve movie ID from URI route
    @movie = Movie.find(id) # look up movie by unique ID
    # will render app/views/movies/show.<extension> by default
  end

  def index
    @all_ratings = Movie.all_ratings
    @movies = Movie.with_ratings(ratings_list, sort_by)
    @ratings_to_show_hash = ratings_hash
    @sort_by = sort_by
    # remember the correct settings for next time
    session['ratings'] = ratings_list
    session['sort_by'] = @sort_by
  end

  def new
    # default: render 'new' template
  end

  def create
    @movie = Movie.create!(movie_params)
    flash[:notice] = "#{@movie.title} was successfully created."
    redirect_to movies_path
  end

  def edit
    @movie = Movie.find params[:id]
  end

  def update
    @movie = Movie.find params[:id]
    @movie.update!(movie_params)
    flash[:notice] = "#{@movie.title} was successfully updated."
    redirect_to movie_path(@movie)
  end

  def destroy
    @movie = Movie.find(params[:id])
    @movie.destroy
    flash[:notice] = "Movie '#{@movie.title}' deleted."
    redirect_to movies_path
  end

  def search_tmdb
    
    if params[:title].nil? && params[:release_year].nil? && params[:language].nil?
      @movies = []
      return
    end

    if params[:title].to_s.strip.empty?
      flash[:warning] = 'Please fill in all required fields!'
      @movies = []
      return
    end

    query = {
      title: params[:title],
      release_year: params[:release_year],
      language: params[:language]
    }

    @movies = Movie.find_in_tmdb(query)
    if @movies.nil? || @movies.empty?
      flash[:warning] = 'No movies found with given parameters!'
    end
  end

  def add_movie
    movie_params = params.permit(:title, :rating, :release_date, :overview)
    movie = Movie.create!(
      title: movie_params[:title],
      rating: movie_params[:rating].presence || 'R',
      description: movie_params[:overview],
      release_date: movie_params[:release_date]
    )
    flash[:notice] = "#{movie.title} was successfully added to RottenPotatoes."
    redirect_to search_tmdb_path
  end

  private

  def force_index_redirect
    return unless !params.key?(:ratings) || !params.key?(:sort_by)

    flash.keep
    url = movies_path(sort_by: sort_by, ratings: ratings_hash)
    redirect_to url
  end

  def ratings_list
    params[:ratings]&.keys || session[:ratings] || Movie.all_ratings
  end

  def ratings_hash
    ratings_list.to_h { |item| [item, "1"] }
  end

  def sort_by
    requested = params[:sort_by] || session[:sort_by]
    ALLOWED_SORTS.include?(requested) ? requested : 'id'
  end
end
