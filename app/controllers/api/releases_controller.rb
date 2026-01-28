class Api::ReleasesController < ApplicationController
  DEFAULT_PER_PAGE = 10

  def index
    base = Release.includes(:album, :artists).order(released_at: :desc)
    filtered = apply_filter(base)
    paginated = paginate(filtered)
  
    render json: {
      meta: meta(filtered),
      data: serialize(paginated)
    }
  end

  private

  def apply_filter(scope)
    case params[:filter]
    when "past"
      scope.past
    when "upcoming"
      scope.upcoming
    else
      scope
    end
  end

  def paginate(scope)
    page = [params.fetch(:page, 1).to_i, 1].max
    per_page = [
      params.fetch(:per_page, DEFAULT_PER_PAGE).to_i,
      1
    ].max
  
    scope.limit(per_page).offset((page - 1) * per_page)
  end

  def meta(scope)
    page = [params.fetch(:page, 1).to_i, 1].max
    per_page = [params.fetch(:per_page, DEFAULT_PER_PAGE).to_i, 1].max
    total = scope.count
  
    {
      page: page,
      per_page: per_page,
      total_pages: (total.to_f / per_page).ceil,
      total_count: total
    }
  end

  def serialize(releases)
    releases.map do |release|
      {
        id: release.id,
        name: release.name,
        released_at: release.released_at,
        album: if release.album
          {
            id: release.album.id,
            name: release.album.name,
            duration_in_minutes: release.album.duration_in_minutes
          }
        else
          {}
        end,
        artists: release.artists.map do |artist|
          { id: artist.id, name: artist.name }
        end
      }
    end
  end
end