class CreateMediaItems < ActiveRecord::Migration[7.1]
  def change
    create_table :media_items do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.integer :media_type, null: false
      t.integer :duration_seconds
      t.integer :status, null: false, default: 0
      t.datetime :deleted_at

      t.timestamps
    end
    add_index :media_items, :media_type
    add_index :media_items, :status
    add_index :media_items, :deleted_at
  end
end
