class CreateRatings < ActiveRecord::Migration[8.1]
  def change
    create_table :ratings do |t|
      t.references :plan, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :score, null: false
      t.text :note

      t.timestamps
    end

    add_index :ratings, [:plan_id, :user_id], unique: true
  end
end
