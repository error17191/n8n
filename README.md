## n8n via Docker Compose

This project runs n8n with Postgres using Docker Compose.

### Prerequisites
- Docker and Docker Compose Plugin installed
- Port 5678 available on your host

### Setup
1. Copy the example env and review values:
   ```bash
   cp .env.example .env
   ```
   - Change `POSTGRES_PASSWORD` for anything beyond local use.
   - If exposing publicly, set `N8N_PROTOCOL=https` and adjust `WEBHOOK_URL`.

### Run
```bash
docker compose up -d
```
Then open: `http://localhost:5678`

Tail logs:
```bash
docker compose logs -f
```

Stop and remove containers:
```bash
docker compose down
```

### Data Persistence
- Postgres data: Docker volume `postgres_data`
- n8n data (workflows, creds, etc.): Docker volume `n8n_data`

### Configuration Notes
- Environment variables are defined in `docker-compose.yml` and read from `.env`.
- Timezone defaults to `Etc/UTC`. Adjust `GENERIC_TIMEZONE` and `TZ` as needed.

### Security Tips
- Do not commit `.env`. Keep secrets out of version control.
- Put n8n behind a reverse proxy (e.g., Traefik, Nginx) with HTTPS in production.




