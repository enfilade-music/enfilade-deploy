# enfilade-deploy

Deployment manifests, reverse-proxy examples, backup scripts, and operational documentation for self-hosting **enfilade**.

## License

Apache-2.0 — see [LICENSE](LICENSE).

## Quick Start

```bash
cp .env.example .env
# Edit .env with your host music directory path
docker compose -f compose/compose.yaml up -d
```

See [docs/deployment.md](docs/deployment.md) for details.
