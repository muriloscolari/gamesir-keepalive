# gamesir-keepalive

Fix para o problema de desconexão/reconexão contínua em loop de controles **GameSir** (como *Tegenaria Lite*, *Nova Lite* e modelos similares com ID USB `3537:1093`) no Linux.

---

## 📌 O Problema

Em algumas distribuições Linux, controles GameSir entram em um ciclo de desconexão e reconexão USB a cada ~3 segundos:
```text
usb 1-2: USB disconnect, device number X
usb 1-2: new full-speed USB device number Y
```
Isso ocorre porque o firmware do controle espera que algum processo do sistema mantenha o arquivo de eventos (`/dev/input/js*` ou `/dev/input/by-id/*joystick`) aberto para leitura contínua. Caso contrário, ele sofre um timeout interno e reinicia o barramento USB.

Muitos usuários notam que abrir a **Steam** "resolve" temporariamente o problema — isso acontece porque o subsistema *Steam Input* abre o joystick em segundo plano para escutar comandos.

---

## 🚀 Como este projeto resolve

Este projeto fornece um serviço ultraleve para o `systemd` que:
* Detecta automaticamente a conexão de controles GameSir via `/dev/input/by-id/`.
* Abre o descritor de leitura de eventos em modo bloqueante (consumindo **0% de CPU** e menos de **5MB de RAM**).
* Mantém o sinal ativo (heartbeat), impedindo a desconexão sem precisar manter a Steam aberta.
* Reconecta silenciosamente caso o controle seja desconectado e conectado fisicamente.
* Não interfere em jogos nem no Steam Input (o Linux permite múltiplos leitores simultâneos do dispositivo de entrada).

---

## 📥 Instalação

Clone o repositório e execute o script instalador:

```bash
git clone https://github.com/muriloscolari/gamesir-keepalive.git
cd gamesir-keepalive
./install.sh
```

O `install.sh` faz tudo automaticamente:
1. Copia o script para `~/.local/bin/gamesir-keepalive.py`.
2. Instala e ativa a unidade de usuário do systemd em `~/.config/systemd/user/gamesir-keepalive.service`.
3. Inicia o serviço imediatamente e o configura para inicializar com o seu login.

---

## 🔍 Verificar status

Para checar se o serviço está rodando:

```bash
systemctl --user status gamesir-keepalive.service
```

Para ver os logs do serviço:

```bash
journalctl --user -u gamesir-keepalive.service -f
```

---

## 🗑️ Desinstalação

Se desejar remover:

```bash
cd gamesir-keepalive
./uninstall.sh
```

---

## 📄 Licença

MIT License.
