# PartySnap Database

Database schema and migration scripts for PartySnap application.

## Database Schema

The database consists of 4 main tables:

### Tables

1. **parties** - Stores party/event information
   - `id` - Primary key
   - `name` - Party name
   - `host_name` - Host's name
   - `event_date` - Event date and time
   - `qr_code` - Base64 encoded QR code
   - `created_at`, `updated_at` - Timestamps

2. **guests** - Stores guest information
   - `id` - Primary key
   - `name` - Guest name
   - `party_id` - Foreign key to parties
   - `created_at` - Timestamp

3. **photos** - Stores uploaded photos
   - `id` - Primary key
   - `image_url` - Photo URL
   - `base64_content` - Base64 encoded image (optional)
   - `captured_at` - Photo capture timestamp
   - `party_id` - Foreign key to parties
   - `guest_id` - Foreign key to guests
   - `created_at` - Timestamp

4. **party_stories** - Aggregated story/album for each party
   - `id` - Primary key
   - `party_id` - Foreign key to parties (unique)
   - `title` - Story title
   - `created_at`, `updated_at` - Timestamps

## Setup Instructions

### MySQL

```bash
# Create database
mysql -u root -p -e "CREATE DATABASE partysnap;"

# Run schema
mysql -u root -p partysnap < schema.sql

# Load sample data (optional)
mysql -u root -p partysnap < data.sql
```

### Azure SQL Database

```bash
# Update connection string in persistence.xml
# Run schema using Azure Data Studio or sqlcmd
```

## Migrations

Migration scripts are stored in the `migrations/` directory. Apply them in order:

```bash
mysql -u root -p partysnap < migrations/001_initial_schema.sql
mysql -u root -p partysnap < migrations/002_add_indexes.sql
```

## Backup

```bash
# Backup database
mysqldump -u root -p partysnap > backup_$(date +%Y%m%d).sql

# Restore database
mysql -u root -p partysnap < backup_20251210.sql
```
