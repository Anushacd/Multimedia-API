class Album < ApplicationRecord
  belongs_to :user
  has_many :album_media_items, -> { order(:position) }
  has_many :media_items, through: :album_media_items

  enum visibility: { private: 0, public: 1 }, _prefix: true

  validates :title, presence: true
end