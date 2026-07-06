class CreateAlbums < ActiveRecord::Migration[7.1]
  def change
    create_table :albums do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.integer :visibility, null: false, default: 0

      t.timestamps
    end
    add_index :albums, :visibility
  end
end
