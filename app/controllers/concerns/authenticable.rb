module Authenticable
  extend ActiveSupport::Concern

  def current_user
    return nil unless token.present?

    @current_user ||= User.find(decoded_token[:user_id])
  end

  def authenticate_request!
    render json: { error: { code: "unauthorized", message: "Not authorized" } }, status: :unauthorized unless current_user
  end

  private

  def token
    header = request.headers["Authorization"]
    header&.split(" ")&.last
  end

  def decoded_token
    @decoded_token ||= JsonWebToken.decode(token)
  end
end
