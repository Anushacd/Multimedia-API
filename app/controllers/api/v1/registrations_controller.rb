module Api
  module V1
    class RegistrationsController < ApplicationController
      def create
        user = User.new(registration_params)

        if user.save
          token = JsonWebToken.encode(user_id: user.id)
          render json: { user: user_response(user), token: token }, status: :created
        else
          render json: { error: { code: "unprocessable_entity", message: user.errors.full_messages.to_sentence } },
                 status: :unprocessable_entity
        end
      end

      private

      def registration_params
        params.require(:user).permit(:name, :email, :password)
      end

      def user_response(user)
        { id: user.id, name: user.name, email: user.email, role: user.role }
      end
    end
  end
end
