class MediaItemPolicy
  def initialize(user, media_item)
    @user = user
    @media_item = media_item
  end

  def update?
    owner? || admin?
  end

  def destroy?
    owner? || admin?
  end

  private

  attr_reader :user, :media_item

  def owner?
    media_item.user_id == user.id
  end

  def admin?
    user.admin?
  end
end
