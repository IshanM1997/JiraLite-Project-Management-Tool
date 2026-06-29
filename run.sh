#!/usr/bin/env bash
# =============================================================================
#  JiraLite — Full Project Setup & Run Script
#  Usage:
#    chmod +x run.sh
#    ./run.sh setup      → first-time install + seed
#    ./run.sh start      → start backend + frontend together
#    ./run.sh backend    → Django only
#    ./run.sh frontend   → Angular only
#    ./run.sh seed       → re-seed database
#    ./run.sh reset      → wipe DB and re-seed
#    ./run.sh stop       → kill both servers
#    ./run.sh status     → show running servers
#    ./run.sh logs [backend|frontend]
# =============================================================================
set -e

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$SCRIPT_DIR/backend"
FRONTEND_DIR="$SCRIPT_DIR/frontend"
VENV_DIR="$BACKEND_DIR/venv"
PID_DIR="$SCRIPT_DIR/.pids"
mkdir -p "$PID_DIR"

info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }
header()  { echo -e "\n${BOLD}${BLUE}━━━  $*  ━━━${NC}\n"; }

check_prerequisites() {
  header "Checking prerequisites"
  command -v python3 >/dev/null 2>&1 || error "python3 not found — install Python 3.10+"
  info "Python $(python3 --version) found"
  command -v node >/dev/null 2>&1 || error "Node.js not found — install Node 18+"
  info "Node $(node --version) found"
  command -v npm >/dev/null 2>&1 || error "npm not found"
  info "npm $(npm --version) found"
  success "All prerequisites met"
}

setup_backend() {
  header "Setting up Django backend"
  cd "$BACKEND_DIR"

  if [ ! -d "$VENV_DIR" ]; then
    info "Creating virtual environment…"
    python3 -m venv "$VENV_DIR"
    success "Virtual environment created"
  else
    info "Virtual environment already exists"
  fi

  source "$VENV_DIR/bin/activate"
  info "Installing Python dependencies…"
  pip install --upgrade pip --quiet
  pip install -r requirements.txt --quiet
  success "Dependencies installed"

  [ ! -f ".env" ] && [ -f ".env.example" ] && cp .env.example .env && info ".env created"

  info "Running migrations…"
  python manage.py migrate --run-syncdb 2>&1 | grep -E "(Apply|OK|Creat)" | sed 's/^/  /'
  success "Migrations complete"

  seed_database
  deactivate
}

seed_database() {
  header "Seeding database"
  cd "$BACKEND_DIR"
  source "$VENV_DIR/bin/activate"
  python manage.py seed_data
  deactivate
}

setup_frontend() {
  header "Setting up Angular frontend"
  cd "$FRONTEND_DIR"
  if [ ! -d "node_modules" ]; then
    info "Installing npm packages (this may take a minute)…"
    npm install --legacy-peer-deps 2>&1 | tail -3
    success "npm packages installed"
  else
    info "node_modules already present"
  fi
}

start_backend() {
  info "Starting Django on http://localhost:8000…"
  cd "$BACKEND_DIR"
  source "$VENV_DIR/bin/activate"
  python manage.py runserver 8000 > "$PID_DIR/backend.log" 2>&1 &
  echo $! > "$PID_DIR/backend.pid"
  deactivate
  sleep 2
  if kill -0 "$(cat "$PID_DIR/backend.pid")" 2>/dev/null; then
    success "Django running (PID $(cat "$PID_DIR/backend.pid"))"
    info "API:    http://localhost:8000/api/"
    info "Admin:  http://localhost:8000/admin/"
  else
    error "Django failed — check $PID_DIR/backend.log"
  fi
}

start_frontend() {
  info "Starting Angular on http://localhost:4200…"
  cd "$FRONTEND_DIR"
  npx ng serve --proxy-config proxy.conf.json --port 4200 \
    > "$PID_DIR/frontend.log" 2>&1 &
  echo $! > "$PID_DIR/frontend.pid"

  info "Waiting for Angular to compile…"
  for i in $(seq 1 30); do
    sleep 2
    if grep -qE "(Application bundle generation complete|Compiled successfully|Local:)" \
         "$PID_DIR/frontend.log" 2>/dev/null; then
      success "Angular ready — http://localhost:4200"
      break
    fi
    if ! kill -0 "$(cat "$PID_DIR/frontend.pid")" 2>/dev/null; then
      error "Angular crashed — check $PID_DIR/frontend.log"
    fi
    echo -n "."
  done
  echo ""
}

stop_servers() {
  header "Stopping servers"
  for name in backend frontend; do
    PID_FILE="$PID_DIR/$name.pid"
    if [ -f "$PID_FILE" ]; then
      PID=$(cat "$PID_FILE")
      if kill -0 "$PID" 2>/dev/null; then kill "$PID" && success "$name stopped"; fi
      rm -f "$PID_FILE"
    else
      warn "No PID for $name"
    fi
  done
  pkill -f "manage.py runserver" 2>/dev/null || true
  pkill -f "ng serve"            2>/dev/null || true
}

show_status() {
  header "Server status"
  for name in backend frontend; do
    PID_FILE="$PID_DIR/$name.pid"
    if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
      echo -e "  ${GREEN}●${NC} $name running (PID $(cat "$PID_FILE"))"
    else
      echo -e "  ${RED}●${NC} $name not running"
    fi
  done
}

print_banner() {
  echo ""
  echo -e "${BOLD}${BLUE}╔══════════════════════════════════════════════════════╗${NC}"
  echo -e "${BOLD}${BLUE}║         📋  JiraLite is running!                    ║${NC}"
  echo -e "${BOLD}${BLUE}╠══════════════════════════════════════════════════════╣${NC}"
  echo -e "${BOLD}${BLUE}║${NC}  App     →  ${CYAN}http://localhost:4200${NC}               ${BOLD}${BLUE}║${NC}"
  echo -e "${BOLD}${BLUE}║${NC}  API     →  ${CYAN}http://localhost:8000/api/${NC}          ${BOLD}${BLUE}║${NC}"
  echo -e "${BOLD}${BLUE}║${NC}  Admin   →  ${CYAN}http://localhost:8000/admin/${NC}        ${BOLD}${BLUE}║${NC}"
  echo -e "${BOLD}${BLUE}╠══════════════════════════════════════════════════════╣${NC}"
  echo -e "${BOLD}${BLUE}║${NC}  Demo:  ${YELLOW}demo@jiralite.com${NC} / ${YELLOW}demo1234${NC}           ${BOLD}${BLUE}║${NC}"
  echo -e "${BOLD}${BLUE}║${NC}  Press ${RED}Ctrl+C${NC} or run ${YELLOW}./run.sh stop${NC} to quit      ${BOLD}${BLUE}║${NC}"
  echo -e "${BOLD}${BLUE}╚══════════════════════════════════════════════════════╝${NC}"
  echo ""
}

cleanup() { echo ""; warn "Stopping…"; stop_servers; exit 0; }
trap cleanup INT TERM

case "${1:-help}" in
  setup)
    check_prerequisites
    setup_backend
    setup_frontend
    echo ""
    success "Setup complete! Run './run.sh start' to launch."
    ;;
  start)
    check_prerequisites
    [ ! -d "$VENV_DIR" ]                   && setup_backend  || true
    [ ! -d "$FRONTEND_DIR/node_modules" ]  && setup_frontend || true
    header "Starting JiraLite"
    start_backend
    start_frontend
    print_banner
    wait
    ;;
  backend)
    [ ! -d "$VENV_DIR" ] && setup_backend || true
    start_backend; wait
    ;;
  frontend)
    [ ! -d "$FRONTEND_DIR/node_modules" ] && setup_frontend || true
    start_frontend; wait
    ;;
  seed)
    [ ! -d "$VENV_DIR" ] && error "Run './run.sh setup' first"
    seed_database
    ;;
  reset)
    [ ! -d "$VENV_DIR" ] && error "Run './run.sh setup' first"
    header "Resetting database"
    read -r -p "Delete all data and re-seed? [y/N] " c
    if [[ "$c" =~ ^[Yy]$ ]]; then
      cd "$BACKEND_DIR"
      source "$VENV_DIR/bin/activate"
      rm -f db.sqlite3
      python manage.py migrate --run-syncdb 2>&1 | tail -3
      deactivate
      seed_database
    fi
    ;;
  stop)   stop_servers ;;
  status) show_status  ;;
  logs)
    case "${2:-both}" in
      backend)  tail -f "$PID_DIR/backend.log"  ;;
      frontend) tail -f "$PID_DIR/frontend.log" ;;
      *)
        echo "=== BACKEND (last 20) ===" && tail -20 "$PID_DIR/backend.log"  2>/dev/null || true
        echo ""
        echo "=== FRONTEND (last 20) ===" && tail -20 "$PID_DIR/frontend.log" 2>/dev/null || true
        ;;
    esac
    ;;
  help|*)
    echo ""
    echo -e "${BOLD}JiraLite — Run Script${NC}"
    echo ""
    echo -e "  ${CYAN}./run.sh setup${NC}          Install all deps, migrate, seed"
    echo -e "  ${CYAN}./run.sh start${NC}          Start backend + frontend"
    echo -e "  ${CYAN}./run.sh backend${NC}        Django only (port 8000)"
    echo -e "  ${CYAN}./run.sh frontend${NC}       Angular only (port 4200)"
    echo -e "  ${CYAN}./run.sh seed${NC}           Re-seed the database"
    echo -e "  ${CYAN}./run.sh reset${NC}          Wipe DB and re-seed"
    echo -e "  ${CYAN}./run.sh stop${NC}           Stop all servers"
    echo -e "  ${CYAN}./run.sh status${NC}         Show server status"
    echo -e "  ${CYAN}./run.sh logs [backend|frontend]${NC}"
    echo ""
    echo -e "  ${BOLD}First time?${NC}  ${YELLOW}./run.sh setup && ./run.sh start${NC}"
    echo ""
    ;;
esac
