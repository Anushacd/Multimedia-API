class User< ApplicationRecord
  has_secure_password
  has_many :media_items, dependent: :destroy
  has_many :albums, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy

  before_save { email.downcase! }

  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }

  enum role: {user: 0, admin: 1}
end