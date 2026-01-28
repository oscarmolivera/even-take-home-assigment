# Music Releases API

This is a Ruby on Rails application that provides a simple API for managing and querying music releases, including associated albums and artists. It supports filtering releases by past or upcoming dates, pagination, and nested serialization of related data.

The app is designed as a backend API with a PostgreSQL database. It includes seed data generation, RSpec tests, and Docker support for easy development and deployment.

## Features

- **API Endpoint**: Fetch releases with optional filters (`past` or `upcoming`) and pagination.
- **Associations**: Releases are linked to albums (one-to-one) and artists (many-to-many).
- **Serialization**: Responses include nested album details (name, duration) and artist lists.
- **Scopes**: Custom scopes for past and upcoming releases based on `released_at`.
- **Testing**: Comprehensive RSpec tests for the API controller, covering filtering, pagination, and edge cases.
- **Seeding**: A script to generate sample data with Faker for artists, releases, and albums.
- **Containerization**: Dockerfile and docker-compose for local development.

## Requirements

- Ruby 3.2.2
- Rails 7.0+
- PostgreSQL
- Docker (optional, for containerized setup)

## Installation

### Without Docker

1. Clone the repository:

   ``` ruby
   git clone <repository-url>
   cd <repository-directory>
   ```

2. Install dependencies:

   ```ruby
   bundle install
   ```

3. Set up the database:
   - Create a `.env` file with your database credentials (using `dotenv-rails`):

     ```ruby
     DATABASE_URL=postgres://db_user:password@localhost:5432/music_releases_db
     ```

   - Create and migrate the database:

     ```ruby
     rails db:create
     rails db:migrate
     ```

4. Seed the database with sample data:

   ```ruby
   rails db:seed
   ```

5. Start the server:

   ```ruby
   rails server
   ```

   The API will be available at `http://localhost:3000`.

### With Docker

1. Clone the repository (as above).

2. Build and start the services:

   ```ruby
   docker-compose build
   docker-compose up
   ```

3. In a new terminal, set up the database inside the container:

   ```ruby
   docker-compose exec app rails db:create
   docker-compose exec app rails db:migrate
   docker-compose exec app rails db:seed
   ```

4. The API will be available at `http://localhost:3000`.

## Usage

### API Endpoint

- **GET /api/releases**
  - Fetches a paginated list of releases, ordered by `released_at` descending.
  - Query Parameters:
    - `filter`: Optional. Values: `past` (releases before now) or `upcoming` (releases from now onward). Invalid values are ignored.
    - `page`: Optional. Page number (default: 1).
    - `per_page`: Optional. Items per page (default: 10, minimum: 1).
  - Response Format: JSON with `meta` (pagination info) and `data` (array of releases).
  - Example Response:

    ```json
    {
      "meta": {
        "page": 1,
        "per_page": 10,
        "total_pages": 1,
        "total_count": 3
      },
      "data": [
        {
          "id": 1,
          "name": "Upcoming Release",
          "released_at": "2026-02-11T10:10:00Z",
          "album": {
            "id": 1,
            "name": "New Album",
            "duration_in_minutes": 55
          },
          "artists": [
            {
              "id": 2,
              "name": "Artist B"
            }
          ]
        },
        // ... more releases
      ]
    }
    ```

  - Notes:
    - If a release has no album, `album` is an empty object `{}`.
    - If a release has no artists, `artists` is an empty array `[]`.

### Example Requests

- All releases: `GET http://localhost:3000/api/releases`
- Past releases, page 2, 5 per page: `GET http://localhost:3000/api/releases?filter=past&page=2&per_page=5`
- Upcoming releases: `GET http://localhost:3000/api/releases?filter=upcoming`

## Database Schema

- **artists**: Stores artist names.
- **releases**: Stores release names and release dates.
- **albums**: Stores album names, durations, linked to one artist and optionally one release.
- **artist_releases**: Join table for many-to-many between artists and releases.

Foreign keys ensure data integrity.

## Testing

Run the test suite with RSpec:

```bash
bundle exec rspec
```

The tests cover:

- Default listing and ordering.
- Nested data inclusion.
- Pagination.
- Filtering (past, upcoming, invalid).
- Edge cases (releases without albums or artists).

## Development Notes

- **Models**:
  - `Release`: Has one album, many artists (via `artist_releases`).
  - `Album`: Belongs to artist and optional release.
- **Controller**: `Api::ReleasesController` handles indexing with private methods for filtering, pagination, metadata, and serialization.
- **Seeding**: Generates 20 artists, 50 releases (25 past, 25 future), albums for each release, and random collaborations.
- **Gems**: Includes `faker` for seeding, `factory_bot_rails` for tests, `pg` for PostgreSQL, etc.

## Contributing

Feel free to open issues or pull requests. Ensure tests pass and follow Rails conventions.

## License

This project is open-source under the MIT License.
