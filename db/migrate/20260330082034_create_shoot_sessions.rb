class CreateShootSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :shoot_sessions do |t|
      t.references :plan, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime :started_at, null: false
      t.datetime :completed_at
      t.integer :shots_completed, default: 0, null: false
      t.integer :shots_skipped, default: 0, null: false
      t.jsonb :shot_data, default: []
      t.string :result_url
      t.datetime :result_added_at

      t.timestamps
    end

    # plan_id and user_id indexes already created by t.references
  end
end
