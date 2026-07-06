class Like < ApplicationRecord
  belongs_to :user
  belongs_to :media_item

  validates :user_id, uniqueness: { scope: :media_item_id }
end