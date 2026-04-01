class CreateShots < ActiveRecord::Migration[8.1]
  def change
    create_table :shots do |t|
      t.references :plan, null: false, foreign_key: true
      t.integer :position, null: false
      t.string :shot_name, null: false
      t.text :purpose
      t.string :framing
      t.string :camera_movement
      t.integer :duration_seconds
      t.text :pro_tip
      t.text :beginner_note
      t.text :voiceover_line

      t.timestamps
    end

    add_index :shots, [:plan_id, :position]
  end
end
