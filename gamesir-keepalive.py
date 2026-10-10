#!/usr/bin/env python3
"""
GameSir Controller Keepalive Service
Mantém o dispositivo de entrada do GameSir aberto para leitura contínua,
evitando que o firmware do controle entre no ciclo de timeout e reinicie a porta USB.
"""

import glob
import os
import sys
import time

def find_gamesir_device():
    # Procura por dispositivos joystick da GameSir em /dev/input/by-id/
    patterns = [
        "/dev/input/by-id/*GameSir*joystick*",
        "/dev/input/by-id/*3537*joystick*",
    ]
    for pattern in patterns:
        matches = glob.glob(pattern)
        if matches:
            return matches[0]
    return None

def main():
    print("Iniciando GameSir Keepalive Service...", flush=True)
    while True:
        device_path = find_gamesir_device()
        if not device_path or not os.path.exists(device_path):
            time.sleep(1)
            continue

        try:
            print(f"Dispositivo GameSir encontrado em {device_path}. Abrindo descritor...", flush=True)
            with open(device_path, "rb") as dev:
                print("Conexão mantida ativa com sucesso.", flush=True)
                while True:
                    # Leitura bloqueante de eventos; consome 0% de CPU
                    data = dev.read(64)
                    if not data:
                        break
        except (OSError, IOError) as e:
            # Ocorre quando o controle é desconectado fisicamente
            print(f"Dispositivo desconectado ou indisponível: {e}. Aguardando reconexão...", flush=True)
            time.sleep(1)
        except Exception as e:
            print(f"Erro inesperado: {e}", file=sys.stderr, flush=True)
            time.sleep(1)

if __name__ == "__main__":
    main()
