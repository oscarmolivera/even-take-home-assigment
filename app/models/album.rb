class Album < ApplicationRecord
  belongs_to :release, optional: true
  belongs_to :artist
end
