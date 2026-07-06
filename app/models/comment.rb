class Comment < ApplicationRecord
  belongs_to :user
  belongs_to :media_item

  validates :body, presence: true
end