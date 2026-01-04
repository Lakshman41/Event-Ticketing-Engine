class CreateEvents < ActiveRecord::Migration[7.0]
  def change
    create_table :events do |t|
      t.string :title, null: false
      t.datetime :start_time, null: false
      t.datetime :end_time, null: false
      t.integer :total_seats, null: false, default: 0

      t.timestamps
    end

    add_index :events, :start_time
    add_index :events, :end_time
  end
end

