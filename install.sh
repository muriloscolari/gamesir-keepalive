#!/usr/bin/env bash
set -e

# Cores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # Sem cor

echo -e "${BLUE}==========================================${NC}"
echo -e "${BLUE}  GameSir Controller Keepalive Installer  ${NC}"
echo -e "${BLUE}==========================================${NC}"

# Verificar se python3 está disponível
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}[ERRO] Python 3 não foi encontrado. Por favor, instale o python3 primeiro.${NC}"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
SYSTEMD_USER_DIR="$HOME/.config/systemd/user"

echo -e "${YELLOW}[*] Criando diretórios necessários...${NC}"
mkdir -p "$BIN_DIR"
mkdir -p "$SYSTEMD_USER_DIR"

echo -e "${YELLOW}[*] Instalando script executável em $BIN_DIR...${NC}"
cp "$SCRIPT_DIR/gamesir-keepalive.py" "$BIN_DIR/gamesir-keepalive.py"
chmod +x "$BIN_DIR/gamesir-keepalive.py"

echo -e "${YELLOW}[*] Instalando arquivo de serviço do systemd em $SYSTEMD_USER_DIR...${NC}"
cp "$SCRIPT_DIR/gamesir-keepalive.service" "$SYSTEMD_USER_DIR/gamesir-keepalive.service"

echo -e "${YELLOW}[*] Recarregando daemon do systemd de usuário...${NC}"
systemctl --user daemon-reload

echo -e "${YELLOW}[*] Ativando e iniciando o serviço...${NC}"
systemctl --user enable --now gamesir-keepalive.service

echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}  Instalação concluída com sucesso!      ${NC}"
echo -e "${GREEN}==========================================${NC}"
echo ""
systemctl --user status gamesir-keepalive.service --no-pager || true
