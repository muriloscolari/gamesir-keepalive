#!/usr/bin/env bash
set -euo pipefail

if [ "${EUID:-$(id -u)}" -ne 0 ]; then
    echo "Execute este script como root (ex: sudo ./kernel-patch/uninstall-dkms.sh)" >&2
    exit 1
fi

PKG_NAME="xpad-gamesir"
PKG_VER="1.0"
SRC_DIR="/usr/src/${PKG_NAME}-${PKG_VER}"

echo "[1/3] Removendo módulo DKMS ${PKG_NAME}/${PKG_VER}..."
dkms remove -m "${PKG_NAME}" -v "${PKG_VER}" --all 2>/dev/null || true
rm -rf "${SRC_DIR}"

echo "[2/3] Atualizando dependências de módulos (depmod)..."
depmod -a

echo "[3/3] Restaurando driver xpad original do kernel..."
rmmod xpad 2>/dev/null || true
modprobe xpad

echo "[OK] Módulo DKMS removido. Driver ativo: $(modinfo -n xpad)"
