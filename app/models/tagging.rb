class Tagging < ApplicationRecord
  belongs_to :tag
  belongs_to :media_item

  validates :tag_id, uniqueness: { scope: :media_item_id }
end