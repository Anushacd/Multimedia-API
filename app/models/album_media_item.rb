class AlbumMediaItem< ApplicationRecord
  belongs_to :album
  belongs_to :media_item

  validates :album_id, uniqueness: { scope: :media_item_id }
end