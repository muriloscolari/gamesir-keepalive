#!/usr/bin/env bash
set -euo pipefail

if [ "${EUID:-$(id -u)}" -ne 0 ]; then
    echo "Execute este script como root (ex: sudo ./kernel-patch/install-dkms.sh)" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_NAME="xpad-gamesir"
PKG_VER="1.0"
SRC_DIR="/usr/src/${PKG_NAME}-${PKG_VER}"

echo "[1/4] Preparando fontes em ${SRC_DIR}..."
dkms remove -m "${PKG_NAME}" -v "${PKG_VER}" --all 2>/dev/null || true
rm -rf "${SRC_DIR}"
mkdir -p "${SRC_DIR}"
install -m 644 "${SCRIPT_DIR}/xpad.c" "${SRC_DIR}/xpad.c"
install -m 644 "${SCRIPT_DIR}/Makefile" "${SRC_DIR}/Makefile"
install -m 644 "${SCRIPT_DIR}/dkms.conf" "${SRC_DIR}/dkms.conf"

echo "[2/4] Registrando e compilando módulo via DKMS..."
dkms add -m "${PKG_NAME}" -v "${PKG_VER}"
dkms build -m "${PKG_NAME}" -v "${PKG_VER}"

echo "[3/4] Instalando módulo no kernel..."
dkms install -m "${PKG_NAME}" -v "${PKG_VER}" --force

echo "[4/4] Recarregando driver xpad..."
rmmod xpad 2>/dev/null || true
modprobe xpad

echo ""
echo "[OK] Módulo DKMS instalado e ativo!"
echo "Arquivo carregado: $(modinfo -n xpad)"
dkms status -m "${PKG_NAME}"
