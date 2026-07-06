class ApplicationController < ActionController::API
  include Authenticable

  rescue_from JWT::DecodeError, with: :render_unauthorized
  rescue_from ActionController::ParameterMissing, with: :render_bad_request
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

  private

  def render_unauthorized
    render json: { error: { code: "unauthorized", message: "Not authorized" } }, status: :unauthorized
  end

  def render_bad_request(exception)
    render json: { error: { code: "bad_request", message: exception.message } }, status: :bad_request
  end

  def render_not_found(exception)
    render json: { error: { code: "not_found", message: "#{exception.model} not found" } }, status: :not_found
  end

  def render_forbidden
    render json: { error: { code: "forbidden", message: "You are not authorized to perform this action" } },
           status: :forbidden
  end
end
