class MediaItem < ApplicationRecord
  belongs_to :user
  has_one_attached :file
  has_many :taggings
  has_many :tags, through: :taggings
  has_many :album_media_items
  has_many :albums, through: :album_media_items
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy

  enum media_type: { image: 0, video: 1, audio: 2 }
  enum status: { processing: 0, active: 1, archived: 2 }

  validates :title, presence: true
  validates :media_type, presence: true
  validates :file, presence: true

  default_scope { where(deleted_at: nil) }
end