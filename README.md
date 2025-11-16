# n8n Server with Docker Compose

A complete Docker Compose setup for running n8n workflow automation with multiple databases and supporting services. **For local development only.**

## 📋 Overview

This project provides a containerized environment with the following services:

- **n8n** - Workflow automation platform
- **n8n-internal-db** - PostgreSQL database for n8n's internal data
- **external-db** - PostgreSQL database for business/external data
- **twilio-mock** - Mock Twilio API service
- **twilio-mock-db** - PostgreSQL database for Twilio mock data
- **metabase** - Business intelligence and analytics platform
- **metabase-postgres** - PostgreSQL database for Metabase

## 🚀 Quick Start

### Prerequisites

- **Docker** (version 20.10 or higher)
- **Docker Compose** (version 2.0 or higher)
- **Node.js** (v18 or higher) - for database seeding script
- **npm** - for installing seeding dependencies

### Setup

1. **Create your environment file:**
   ```bash
   cp .env.example .env
   ```

2. **Start all services:**
   ```bash
   docker compose up -d
   ```

3. **Access n8n:**
   - Open your browser: `http://localhost:5678`
   - Complete the initial setup wizard

## 📚 Services & Ports

| Service | Container Name | Host Port | Description |
|---------|---------------|-----------|-------------|
| **n8n** | `n8n` | 5678 | Workflow automation UI |
| **n8n-internal-db** | `n8n-internal-db` | 5432 | n8n's PostgreSQL database |
| **external-db** | `external-db` | 5434 | Business data PostgreSQL |
| **twilio-mock** | `twilio-mock` | 3001 | Mock Twilio API service |
| **twilio-mock-db** | `twilio-mock-db` | 5435 | Twilio mock PostgreSQL |
| **metabase** | `metabase` | 3000 | Analytics dashboard |
| **metabase-postgres** | `metabase-postgres` | 5433 | Metabase PostgreSQL |

All ports are configurable via environment variables in `.env` file.

## 🗄️ Database Seeding

The `external-db` comes with schema but no data. To populate it with realistic test data:

1. **Install dependencies:**
   ```bash
   npm install
   ```

2. **Run the seeding script:**
   ```bash
   npm run seed
   ```

   Or with custom counts:
   ```bash
   CUSTOMER_COUNT=5000 PRODUCT_COUNT=100 ORDER_COUNT=10000 npm run seed
   ```

3. **Verify data:**
   ```bash
   docker exec -it external-db psql -U external -d external -c "SELECT COUNT(*) FROM customers;"
   ```

## 🔧 Common Operations

### View Logs

```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f n8n
docker compose logs -f external-db
```

### Stop Services

```bash
# Stop all services
docker compose down

# Stop and remove volumes (⚠️ deletes all data)
docker compose down -v
```

### Restart Services

```bash
# Restart all services
docker compose restart

# Restart specific service
docker compose restart n8n
```

### View Service Status

```bash
# List running containers
docker compose ps
```

### Access Service Shells

```bash
# n8n container
docker exec -it n8n sh

# Database containers
docker exec -it n8n-internal-db psql -U n8n -d n8n
docker exec -it external-db psql -U external -d external
```

## 🐛 Troubleshooting

### Services Won't Start

1. **Check port conflicts:**
   ```bash
   # Check if ports are in use
   netstat -tulpn | grep -E '5678|5432|5433|5434|5435|3000|3001'
   ```

2. **View error logs:**
   ```bash
   docker compose logs <service-name>
   ```

### Database Connection Issues

1. **Verify database is healthy:**
   ```bash
   docker compose ps
   # Check for "healthy" status
   ```

2. **Test database connection:**
   ```bash
   docker exec -it <db-container> pg_isready -U <user>
   ```

### n8n Access Issues

1. **Verify n8n is running:**
   ```bash
   docker compose ps n8n
   curl http://localhost:5678/healthz
   ```

2. **Check n8n logs:**
   ```bash
   docker compose logs -f n8n
   ```

3. **Reset n8n (⚠️ deletes workflows):**
   ```bash
   docker compose down
   docker volume rm n8n-server_n8n_data
   docker compose up -d
   ```

### Seeding Script Issues

1. **Verify Node.js dependencies:**
   ```bash
   npm install
   ```

2. **Check database connection:**
   ```bash
   # Ensure external-db is running
   docker compose ps external-db
   
   # Test connection
   docker exec -it external-db psql -U external -d external -c "SELECT 1;"
   ```

## 📊 Data Persistence

All data is stored in Docker volumes:

- `n8n_internal_db_data` - n8n database
- `n8n_data` - n8n application data
- `external_db_data` - Business data
- `twilio_mock_postgres_data` - Twilio mock data
- `metabase_postgres_data` - Metabase database
- `metabase_data` - Metabase application data

**Note:** Data persists between container restarts. Use `docker compose down -v` to remove volumes and start fresh.

## 🔗 Useful Links

- **n8n Documentation:** https://docs.n8n.io/
- **Metabase Documentation:** https://www.metabase.com/docs/
- **Docker Compose Documentation:** https://docs.docker.com/compose/

---

**Need Help?** Check the troubleshooting section or review service logs with `docker compose logs -f <service-name>`
