class CreateBookings < ActiveRecord::Migration[7.0]
  def change
    create_table :bookings do |t|
      t.references :user, null: false, foreign_key: true
      t.references :ticket_type, null: false, foreign_key: true
      t.integer :status, null: false, default: 0
      t.string :payment_token
      t.string :idempotency_key, null: false

      t.timestamps
    end

    # Add indexes only if they don't exist (references automatically create indexes)
    add_index :bookings, :user_id unless index_exists?(:bookings, :user_id)
    add_index :bookings, :ticket_type_id unless index_exists?(:bookings, :ticket_type_id)
    add_index :bookings, :status unless index_exists?(:bookings, :status)
    add_index :bookings, :idempotency_key, unique: true unless index_exists?(:bookings, :idempotency_key)
    add_index :bookings, :payment_token unless index_exists?(:bookings, :payment_token)
  end
end

