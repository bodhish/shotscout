class CreateLocations < ActiveRecord::Migration[8.1]
  def change
    create_table :locations do |t|
      t.string :name, null: false
      t.string :place_id
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.string :city
      t.string :state
      t.string :country
      t.text :place_types, array: true, default: []
      t.integer :plans_count, default: 0, null: false

      t.timestamps
    end

    add_index :locations, :place_id, unique: true
    add_index :locations, [:latitude, :longitude]
  end
end
