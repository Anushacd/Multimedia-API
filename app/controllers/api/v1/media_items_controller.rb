module Api
  module V1
    class MediaItemsController < ApplicationController
      before_action :authenticate_request!, only: [:create, :update, :destroy]

      rescue_from ArgumentError, with: :render_invalid_media_type

      def create
        media_item = current_user.media_items.new(media_item_params)

        if media_item.save
          render json: media_item_response(media_item), status: :created
        else
          render json: { error: { code: "unprocessable_entity", message: media_item.errors.full_messages.to_sentence } },
                 status: :unprocessable_entity
        end
      end

      def show
        media_item = MediaItem.find(params[:id])
        render json: media_item_response(media_item), status: :ok
      end

      def update
        media_item = MediaItem.find(params[:id])

        if MediaItemPolicy.new(current_user, media_item).update?
          if media_item.update(media_item_params)
            render json: media_item_response(media_item), status: :ok
          else
            render json: { error: { code: "unprocessable_entity", message: media_item.errors.full_messages.to_sentence } },
                   status: :unprocessable_entity
          end
        else
          render_forbidden
        end
      end

      def destroy
        media_item = MediaItem.find(params[:id])

        if MediaItemPolicy.new(current_user, media_item).destroy?
          media_item.update(deleted_at: Time.current)
          head :no_content
        else
          render_forbidden
        end
      end

      private

      def media_item_params
        params.require(:media_item).permit(:title, :description, :media_type, :duration_seconds, :file)
      end

      def media_item_response(media_item)
        {
          id: media_item.id,
          title: media_item.title,
          description: media_item.description,
          media_type: media_item.media_type,
          status: media_item.status,
          duration_seconds: media_item.duration_seconds,
          file_url: media_item.file.attached? ? rails_blob_url(media_item.file) : nil
        }
      end

      def render_invalid_media_type
        render json: { error: { code: "unprocessable_entity", message: "Invalid media_type" } },
               status: :unprocessable_entity
      end
    end
  end
end
