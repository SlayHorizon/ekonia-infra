#!/usr/bin/env bash
set -euo pipefail

# --- Config --------------------------------------------------------------
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CADDY_SRC="$REPO_DIR/caddy/Caddyfile"
CADDY_DST="/etc/caddy/Caddyfile"

ACTION="${1:---prod}"   # --prod | --beta | --all

# --- Helpers -------------------------------------------------------------
deploy_caddy() {
  echo "==> Checking Caddy deployment..."
  
  # Check if Caddy is installed
  if ! command -v caddy &> /dev/null; then
    echo "   Caddy not found, skipping Caddy deployment"
    return 0
  fi
  
  # Check if source Caddyfile exists
  if [[ ! -f "$CADDY_SRC" ]]; then
    echo "   Source Caddyfile not found: $CADDY_SRC"
    return 0
  fi
  
  # Check if destination exists and if source is newer
  if [[ -f "$CADDY_DST" ]] && [[ "$CADDY_SRC" -nt "$CADDY_DST" ]]; then
    echo "   Caddyfile has changed, updating..."
    sudo cp "$CADDY_SRC" "$CADDY_DST"
    sudo caddy validate --config "$CADDY_DST"
    
    # Only restart if Caddy is running
    if sudo systemctl is-active caddy &>/dev/null; then
      echo "   Caddy is running, reloading..."
      sudo systemctl reload caddy || sudo systemctl restart caddy
    else
      echo "   Caddy is not running, starting..."
      sudo systemctl start caddy
    fi
  else
    echo "   Caddyfile unchanged, skipping Caddy deployment"
  fi
}

link_unit() {
  local unit_path="$1"
  [[ -f "$unit_path" ]] || { echo "Missing unit: $unit_path"; exit 1; }
  sudo systemctl link -f "$unit_path" >/dev/null
}

restart_if_enabled() {
  local unit="$1"
  if sudo systemctl is-enabled "$unit" &>/dev/null; then
    sudo systemctl restart "$unit"
  fi
}

deploy_prod() {
  echo "==> Linking systemd (prod)"
  link_unit "$REPO_DIR/systemd/prod/gateway.service"
  link_unit "$REPO_DIR/systemd/prod/master.service"
  link_unit "$REPO_DIR/systemd/prod/world@.service"

  echo "==> Restarting enabled prod units (if enabled)"
  restart_if_enabled gateway
  restart_if_enabled master
  restart_if_enabled world@1

  echo "   (Enable with: sudo systemctl enable --now master gateway world@1)"
}

deploy_beta() {
  echo "==> Linking systemd (beta)"
  link_unit "$REPO_DIR/systemd/beta/gateway-beta.service"
  link_unit "$REPO_DIR/systemd/beta/master-beta.service"
  link_unit "$REPO_DIR/systemd/beta/world-beta@.service"

  echo "==> Restarting enabled beta units (if enabled)"
  restart_if_enabled gateway-beta
  restart_if_enabled master-beta
  restart_if_enabled world-beta@1

  echo "   (Enable with: sudo systemctl enable --now master-beta gateway-beta world-beta@1)"
}

# --- Run -----------------------------------------------------------------
case "$ACTION" in
  --prod)    
    deploy_caddy
    deploy_prod
    ;;
  --beta)    
    deploy_caddy
    deploy_beta
    ;;
  --all)     
    deploy_caddy
    deploy_prod
    deploy_beta
    ;;
  *)         
    echo "Usage: $0 [--prod|--beta|--all]"; 
    echo "  --prod: Deploy Caddy (if changed) + production units"
    echo "  --beta: Deploy Caddy (if changed) + beta units"
    echo "  --all:  Deploy Caddy (if changed) + all units"
    exit 1 
    ;;
esac

# Single daemon-reload after all operations
echo "==> daemon-reload"
sudo systemctl daemon-reload

echo "OK."
