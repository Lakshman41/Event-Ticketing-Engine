#!/usr/bin/env ruby
# Migration script that properly initializes Rails and runs migrations
# Usage: bundle exec ruby script/migrate.rb

require_relative '../config/environment'

begin
  puts "Connecting to database..."
  ActiveRecord::Base.establish_connection
  
  # Verify connection
  ActiveRecord::Base.connection.execute("SELECT 1")
  puts "✓ Database connection established"
  
  # Check if schema_migrations table exists
  unless ActiveRecord::Base.connection.table_exists?('schema_migrations')
    puts "\nCreating schema_migrations table..."
    ActiveRecord::Base.connection.create_table :schema_migrations, id: false do |t|
      t.string :version, null: false
    end
    ActiveRecord::Base.connection.add_index :schema_migrations, :version, unique: true
  end
  
  # Show current migration status
  puts "\nCurrent migration status:"
  existing_versions = ActiveRecord::Base.connection.execute("SELECT version FROM schema_migrations ORDER BY version").map { |r| r['version'] }
  if existing_versions.any?
    existing_versions.each { |v| puts "  ✓ #{v}" }
  else
    puts "  (no migrations run yet)"
  end
  
  puts "\nRunning migrations..."
  migration_context = ActiveRecord::MigrationContext.new('db/migrate')
  
  # Get pending migrations
  pending = migration_context.migrations.map(&:version) - existing_versions.map(&:to_s)
  
  if pending.any?
    migration_context.migrate
    puts "\n✓ Migrations completed successfully!"
  else
    puts "\n✓ All migrations are up to date!"
  end
  
  # Show final migration status
  puts "\nFinal migration status:"
  ActiveRecord::Base.connection.execute("SELECT version FROM schema_migrations ORDER BY version").each do |row|
    puts "  ✓ #{row['version']}"
  end
  
rescue ActiveRecord::StatementInvalid => e
  if e.message.include?('already exists')
    puts "\n⚠ Warning: Some database objects already exist."
    puts "This usually means migrations were partially run before."
    puts "\nYou can:"
    puts "  1. Manually fix the database state"
    puts "  2. Mark migrations as run: rails db:migrate:status"
    puts "  3. Or continue with: bundle exec ruby script/migrate.rb --force"
    puts "\nError details: #{e.message}"
  else
    puts "\n✗ Database Error: #{e.message}"
    puts e.backtrace.first(5).join("\n")
  end
  exit 1
rescue => e
  puts "\n✗ Error: #{e.message}"
  puts e.backtrace.first(5).join("\n")
  exit 1
end
