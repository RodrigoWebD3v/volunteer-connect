#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() {
  printf '[start] %s\n' "$1"
}

fail() {
  printf '[start] ERROR: %s\n' "$1" >&2
  exit 1
}

require_command() {
  local command_name="$1"

  if ! command -v "$command_name" >/dev/null 2>&1; then
    fail "$command_name nao encontrado. Instale Node.js 20+ e npm 10+ antes de iniciar."
  fi
}

install_if_missing() {
  local path="$1"
  local label="$2"

  if [ ! -d "$path/node_modules" ]; then
    log "$label: instalando dependencias..."
    npm --prefix "$path" install
  else
    log "$label: dependencias ja instaladas."
  fi
}

warn_env() {
  if [ ! -f "$ROOT_DIR/.env" ] && [ ! -f "$ROOT_DIR/backend/.env" ]; then
    log "Aviso: nenhum .env encontrado na raiz ou em backend/.env."
    log "Copie .env.example para .env e preencha as chaves do Supabase para fluxos autenticados."
  fi

  if [ ! -f "$ROOT_DIR/frontend/.env" ]; then
    log "Aviso: frontend/.env nao encontrado. O frontend usara valores padrao quando existirem."
  fi
}

main() {
  cd "$ROOT_DIR"

  require_command node
  require_command npm

  log "Node: $(node --version)"
  log "npm: $(npm --version)"

  install_if_missing "$ROOT_DIR" "Raiz"
  install_if_missing "$ROOT_DIR/backend" "Backend"
  install_if_missing "$ROOT_DIR/frontend" "Frontend"

  warn_env

  log "Backend: http://localhost:3000"
  log "Frontend: http://localhost:5173"
  log "Iniciando sistema. Pressione Ctrl+C para encerrar."

  npm run dev
}

main "$@"
