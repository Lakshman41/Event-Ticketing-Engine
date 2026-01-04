class CreateTicketTypes < ActiveRecord::Migration[7.0]
  def change
    create_table :ticket_types do |t|
      t.string :name, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :allocation, null: false, default: 0
      t.references :event, null: false, foreign_key: true

      t.timestamps
    end

    # Index is automatically created by t.references, but add it explicitly if it doesn't exist
    unless index_exists?(:ticket_types, :event_id)
      add_index :ticket_types, :event_id
    end
  end
end

