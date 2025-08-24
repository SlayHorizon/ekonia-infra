> [!WARNING]
> **Commissioned work** — I am **not the owner** of the content in this repository.  
> Public visibility is **temporary** and at the explicit request of the commissioner.

# Ekonia Online — Infrastructure (Caddy + systemd)

Infrastructure-as-code for the indie MMORPG **Ekonia Online**:
- Caddy reverse proxy (TLS, WebSocket routing).
- systemd units for Gateway, Master, and World servers.
- Production and Beta layouts.

> Configuration files are provided as templates and should be customized for your environment.

## Layout
```
caddy/                 # Caddyfile (copied to /etc/caddy/Caddyfile)
systemd/prod/          # Production units (gateway, master, world@)
systemd/beta/          # Beta units (gateway-beta, master-beta, world-beta@)
configs/prod/          # Production configuration files
configs/beta/          # Beta configuration files
scripts/               # Deployment and management scripts
```

## Deploy
Run on the server with sudo privileges:
```bash
# default = prod
bash scripts/deploy.sh            # deploy caddy + link prod units
bash scripts/deploy.sh --beta     # deploy caddy + link beta units
bash scripts/deploy.sh --all      # both
```

Enable services (first time):
```bash
# prod
sudo systemctl enable --now master gateway world@1
# beta
sudo systemctl enable --now master-beta gateway-beta world-beta@1
```

## Management Scripts
- **deploy.sh** - Deploy Caddy and link systemd units
- **new_release.sh** - Create new release and activate for beta
- **promote_beta_to_prod.sh** - Promote beta release to production
- **rollback_promote.sh** - Rollback production to previous release

## Notes
* WebSocket entrypoints:
  * **Prod**: `wss://ws.ekoniaonline.com` (World #1 at `/world/1`)
  * **Beta**: `wss://ws-beta.ekoniaonline.com`
* Keep `data/`, `logs/`, and environment-specific configs **off-repo** (or encrypted).
* Edit files over SSH comfortably with VS Code "Remote - SSH".
* Services use `${BIN_DIR}` environment variable pointing to symlinks `/srv/ekonia/prod/bin` and `/srv/ekonia/beta/bin`.
