# Event Ticketing Engine

A high-concurrency event ticketing API built with Ruby on Rails 7+ (API Mode), demonstrating mastery of Data Structures, Operating System principles, and Computer Networks.

## Architecture

- **Framework**: Ruby on Rails 7+ (API Mode)
- **Database**: PostgreSQL
- **In-Memory Store**: Redis (for O(1) inventory checks)
- **API Protocol**: GraphQL
- **Background Processing**: Sidekiq + Redis
- **Testing**: RSpec + FactoryBot

## Key Features

1. **O(1) Hot Path**: Redis Bitmap-based inventory reservation
2. **ACID Compliance**: Pessimistic locking for database operations
3. **Idempotency**: Network retry handling via idempotency keys
4. **Background Jobs**: Asynchronous email/PDF generation and booking expiration

## Setup

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Setup database:
   ```bash
   rails db:create
   rails db:migrate
   ```

3. Start Redis (required for Sidekiq and inventory management)

4. Start the server:
   ```bash
   rails server
   ```

5. Access GraphQL endpoint:
   - API: `POST /graphql`
   - GraphiQL UI (development): `GET /graphiql`

## Testing

```bash
bundle exec rspec
```

