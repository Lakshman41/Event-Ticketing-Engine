#!/usr/bin/env ruby
# Script to manually mark migrations as complete
# Usage: bundle exec ruby script/mark_migration_complete.rb

require_relative '../config/environment'

begin
  ActiveRecord::Base.establish_connection
  conn = ActiveRecord::Base.connection
  
  # Mark migration 20240101000003 as complete
  unless conn.execute("SELECT version FROM schema_migrations WHERE version = '20240101000003'").any?
    conn.execute("INSERT INTO schema_migrations (version) VALUES ('20240101000003')")
    puts "✓ Marked migration 20240101000003 as complete"
  else
    puts "Migration 20240101000003 already marked as complete"
  end
  
  # Now try to run remaining migrations
  puts "\nRunning remaining migrations..."
  migration_context = ActiveRecord::MigrationContext.new('db/migrate')
  migration_context.migrate
  
  puts "\n✓ All migrations completed!"
  
rescue => e
  puts "\n✗ Error: #{e.message}"
  exit 1
end

