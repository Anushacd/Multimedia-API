class CreateTaggings < ActiveRecord::Migration[7.1]
  def change
    create_table :taggings do |t|
      t.references :tag, null: false, foreign_key: true
      t.references :media_item, null: false, foreign_key: true

      t.timestamps
    end
    add_index :taggings, [:tag_id, :media_item_id], unique: true
  end
end
