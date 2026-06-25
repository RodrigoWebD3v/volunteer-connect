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

require_major_version() {
  local command_name="$1"
  local current_version="$2"
  local minimum_major="$3"
  local current_major="${current_version%%.*}"

  if [ "$current_major" -lt "$minimum_major" ]; then
    fail "$command_name $current_version encontrado. Use $command_name $minimum_major+ para este projeto."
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

copy_env_example_if_missing() {
  local example_path="$1"
  local target_path="$2"

  if [ ! -f "$target_path" ] && [ -f "$example_path" ]; then
    cp "$example_path" "$target_path"
    log "Criado $target_path a partir de $example_path."
  fi
}

env_value() {
  local key="$1"
  local file

  for file in "$ROOT_DIR/.env" "$ROOT_DIR/backend/.env"; do
    if [ -f "$file" ]; then
      awk -F= -v key="$key" '
        $0 !~ /^[[:space:]]*#/ && $1 == key {
          sub(/^[^=]*=/, "")
          gsub(/^[[:space:]]+|[[:space:]]+$/, "")
          gsub(/^"|"$/, "")
          gsub(/^'\''|'\''$/, "")
          print
          exit
        }
      ' "$file"
    fi
  done
}

is_missing_or_placeholder() {
  local value="$1"

  [ -z "$value" ] && return 0

  case "$value" in
    *seu-projeto* | sua-chave-* | *"[SENHA]"* | *"[PROJECT_REF]"*)
      return 0
      ;;
  esac

  return 1
}

validate_env() {
  local missing=0
  local key value

  copy_env_example_if_missing "$ROOT_DIR/.env.example" "$ROOT_DIR/.env"
  copy_env_example_if_missing "$ROOT_DIR/frontend/.env.example" "$ROOT_DIR/frontend/.env"

  for key in SUPABASE_URL SUPABASE_ANON_KEY SUPABASE_SERVICE_ROLE_KEY; do
    value="$(env_value "$key")"

    if is_missing_or_placeholder "$value"; then
      printf '[start] Variavel obrigatoria invalida ou ausente: %s\n' "$key" >&2
      missing=1
    fi
  done

  if [ "$missing" -eq 1 ]; then
    printf '\n[start] Preencha C:\\Users\\Rodrigo\\Desktop\\volunteer-connect\\.env com os valores reais do Supabase.\n' >&2
    printf '[start] Dica: Supabase Dashboard > Project Settings > API.\n' >&2
    exit 1
  fi
}

main() {
  cd "$ROOT_DIR"

  require_command node
  require_command npm

  node_version="$(node --version | sed 's/^v//')"
  npm_version="$(npm --version)"
  require_major_version "Node.js" "$node_version" 20
  require_major_version "npm" "$npm_version" 10

  log "Node: v$node_version"
  log "npm: $npm_version"

  install_if_missing "$ROOT_DIR" "Raiz"
  install_if_missing "$ROOT_DIR/backend" "Backend"
  install_if_missing "$ROOT_DIR/frontend" "Frontend"

  validate_env

  log "Backend: http://localhost:3000"
  log "Frontend: http://localhost:5173"
  log "Iniciando sistema. Pressione Ctrl+C para encerrar."

  npm run dev
}

main "$@"
