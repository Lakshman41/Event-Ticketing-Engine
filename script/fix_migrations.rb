#!/usr/bin/env ruby
# Script to fix partially run migrations
# Usage: bundle exec ruby script/fix_migrations.rb

require_relative '../config/environment'

begin
  puts "Connecting to database..."
  ActiveRecord::Base.establish_connection
  puts "✓ Database connection established"
  
  conn = ActiveRecord::Base.connection
  
  # Check if ticket_types table exists but migration isn't marked as run
  if conn.table_exists?(:ticket_types) && 
     !conn.execute("SELECT version FROM schema_migrations WHERE version = '20240101000003'").any?
    puts "\nFixing migration 20240101000003..."
    puts "Ticket types table already exists, marking migration as complete..."
    conn.execute("INSERT INTO schema_migrations (version) VALUES ('20240101000003')")
    puts "✓ Migration 20240101000003 marked as complete"
  end
  
  # Check for bookings table
  if conn.table_exists?(:bookings)
    puts "\nBookings table already exists, checking migration status..."
    unless conn.execute("SELECT version FROM schema_migrations WHERE version = '20240101000004'").any?
      conn.execute("INSERT INTO schema_migrations (version) VALUES ('20240101000004')")
      puts "✓ Migration 20240101000004 marked as complete"
    end
  end
  
  puts "\nRunning remaining migrations..."
  migration_context = ActiveRecord::MigrationContext.new('db/migrate')
  migration_context.migrate
  
  puts "\n✓ All migrations completed!"
  
  # Show final status
  puts "\nFinal migration status:"
  conn.execute("SELECT version FROM schema_migrations ORDER BY version").each do |row|
    puts "  ✓ #{row['version']}"
  end
  
rescue => e
  puts "\n✗ Error: #{e.message}"
  puts e.backtrace.first(3).join("\n")
  exit 1
end

