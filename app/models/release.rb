class Release < ApplicationRecord
  has_one :album
  has_many :artist_releases
  has_many :artists, through: :artist_releases

  scope :past, -> { where("released_at < ?", Time.zone.now) }
  scope :upcoming, -> { where("released_at >= ?", Time.zone.now) }
end
