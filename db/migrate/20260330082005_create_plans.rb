class CreatePlans < ActiveRecord::Migration[8.1]
  def change
    create_table :plans do |t|
      t.references :location, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.bigint :forked_from_id
      t.string :title, null: false
      t.string :story_theme
      t.text :hook
      t.string :skill_level, null: false
      t.text :camera_types, array: true, default: []
      t.string :video_intent
      t.string :vibe
      t.string :solo_or_group
      t.string :time_of_day
      t.text :specific_request
      t.integer :total_duration_seconds
      t.text :caption
      t.text :voiceover_script
      t.jsonb :edit_notes, default: {}
      t.jsonb :alternate_conditions, default: {}
      t.string :generation_status, null: false, default: "pending"
      t.boolean :is_public, null: false, default: true
      t.decimal :average_rating, precision: 3, scale: 2, default: 0.0
      t.integer :ratings_count, default: 0, null: false
      t.integer :shoots_count, default: 0, null: false

      t.timestamps
    end

    add_index :plans, [:location_id, :average_rating], order: { average_rating: :desc }
    add_index :plans, :is_public
    add_index :plans, :generation_status
    add_foreign_key :plans, :plans, column: :forked_from_id
  end
end
