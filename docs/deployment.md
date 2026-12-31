# Deployment Guide

## Principles
- Mount user music libraries **read-only** (`:ro`).
- Bind `enfilade-server` to `127.0.0.1:8080` and terminate TLS with a reverse proxy (Caddy/Nginx) for remote access.
- Back up `/data/enfilade.db` using SQLite's online backup command (see `scripts/backup.sh`). `/cache` is disposable.
- Generate a strong `ENFILADE_MASTER_KEY` before adding remote storage credentials (S3/R2/WebDAV).

## VPS Deployment (Music on Local Disk)

### 1. Copy your music library to the VPS (read-only mount)
```bash
ssh user@your-vps "mkdir -p /srv/enfilade/music"
rsync -avh --progress /path/to/your/music/ user@your-vps:/srv/enfilade/music/
```

### 2. Build the server image (or pull from GHCR once published)
On the VPS (with `enfilade-server` and `enfilade-deploy` cloned):
```bash
cd enfilade-server
docker build -t enfilade-server:local .
```

### 3. Configure `.env`
```bash
cd ../enfilade-deploy
cp .env.example .env
# Generate a 32-byte base64 master key:
openssl rand -base64 32
```
Set in `.env`:
- `ENFILADE_IMAGE=enfilade-server:local` (or pinned GHCR tag)
- `ENFILADE_MUSIC_DIR=/srv/enfilade/music`
- `ENFILADE_ADMIN_USERNAME=admin`
- `ENFILADE_ADMIN_PASSWORD=<strong-password>`
- `ENFILADE_MASTER_KEY=<generated-base64-key>`
- `ENFILADE_CORS_ORIGINS=https://your-web-origin.example.com` *(optional; leave empty when serving behind the same origin)*
- `ENFILADE_DOMAIN=music.example.com` *(domain with an A/AAAA record pointing to this host; used by Caddy)*

### 4. Start `enfilade-server` and Caddy
```bash
docker compose -f compose/compose.yaml --env-file .env up -d
curl -fsS http://127.0.0.1:8080/health/ready
```

### 5. Enable HTTPS with Caddy
The Compose stack includes a `caddy` service using the official `caddy:2-alpine` image and `compose/Caddyfile`. It binds ports 80/443 on the host, obtains a Let's Encrypt certificate for `ENFILADE_DOMAIN`, and proxies to `127.0.0.1:8080`. Make sure ports 80 and 443 are reachable from the internet, then check:
```bash
docker logs -f enfilade-caddy
curl -fsS https://music.example.com/api/v1/server/info
```
If you already run Caddy on the host, disable the `caddy` Compose service and use `compose/Caddyfile` with your host installation instead.

### 6. Register `/music` and start the first scan
Log in via `enfilade-web` / `enfilade-mobile` (using `https://music.example.com`) or call the API:
```bash
TOKEN=$(curl -fsS -X POST https://music.example.com/api/v1/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"<strong-password>"}' | jq -r .access_token)

LOC_ID=$(curl -fsS -X POST https://music.example.com/api/v1/storage-locations \
  -H "Authorization: Bearer ${TOKEN}" \
  -H 'Content-Type: application/json' \
  -d '{"name":"VPS Library","provider_type":"local","path":"/music"}' | jq -r .id)

# Starts an async scan (HTTP 202 Accepted)
curl -fsS -X POST "https://music.example.com/api/v1/storage-locations/${LOC_ID}/scan" \
  -H "Authorization: Bearer ${TOKEN}"
```
Check progress anytime via `GET /api/v1/jobs`.
