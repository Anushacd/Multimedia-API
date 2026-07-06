module Api
  module V1
    class SessionsController < ApplicationController
      before_action :authenticate_request!, only: [:destroy]

      def create
        user = User.find_by(email: session_params[:email]&.downcase)

        if user&.authenticate(session_params[:password])
          token = JsonWebToken.encode(user_id: user.id)
          render json: { user: user_response(user), token: token }, status: :ok
        else
          render json: { error: { code: "unauthorized", message: "Invalid email or password" } },
                 status: :unauthorized
        end
      end

      def destroy
        head :no_content
      end

      private

      def session_params
        params.require(:user).permit(:email, :password)
      end

      def user_response(user)
        { id: user.id, name: user.name, email: user.email, role: user.role }
      end
    end
  end
end
