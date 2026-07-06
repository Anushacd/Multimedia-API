class CreateAlbumMediaItems < ActiveRecord::Migration[7.1]
  def change
    create_table :album_media_items do |t|
      t.references :album, null: false, foreign_key: true
      t.references :media_item, null: false, foreign_key: true
      t.integer :position, null: false, default: 0

      t.timestamps
    end
    add_index :album_media_items, [:album_id, :media_item_id], unique: true
  end
end
