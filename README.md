# gamesir-keepalive

Correção para o loop de desconexão/reconexão USB de controles **GameSir** (em especial **GameSir Tegenaria Lite**, USB ID `3537:1093`) no Linux.

---

## 📌 O Problema

No Linux, o controle **GameSir Tegenaria Lite** (`3537:1093`) entra em um loop infinito de desconexão/reconexão USB a cada ~2–3 segundos quando nenhum aplicativo (como a Steam) está lendo o controle:

```text
usb 3-1: USB disconnect, device number X
usb 3-1: new full-speed USB device number Y
```

**Por que isso acontece?**
O driver padrão `xpad` do kernel Linux só faz polling USB (*Interrupt IN*, `EP 2 IN`) enquanto algum programa está com o controle aberto. O firmware do controle, porém, espera polling contínuo (como o Windows faz) e reinicia o USB se ficar ~2 segundos sem ser consultado.

---

## ✅ Solução 1 (Recomendada): Correção no Kernel via DKMS

A correção definitiva modifica diretamente o driver `xpad` do kernel Linux ([kernel-patch/xpad.c](kernel-patch/xpad.c)), adicionando o **GameSir Tegenaria Lite** (`3537:1093`) com uma flag `FLAG_ALWAYS_POLL` para manter o polling USB ativo nativamente — **sem nenhum processo em background**.

### Instalar

```bash
git clone https://github.com/muriloscolari/gamesir-keepalive.git
cd gamesir-keepalive
sudo ./kernel-patch/install-dkms.sh
```

O que isso faz:
1. Instala o driver `xpad` corrigido via **DKMS** (recompila automaticamente quando o kernel atualizar).
2. Recarrega o driver imediatamente, passando a reconhecer o controle como **`GameSir Tegenaria Lite`**.
3. Elimina o loop de desconexão sem precisar de Steam aberta nem de daemon em userspace.

### Verificar se está ativo

```bash
dkms status -m xpad-gamesir
modinfo -n xpad
```

### Desinstalar (voltar ao driver padrão do kernel)

```bash
sudo ./kernel-patch/uninstall-dkms.sh
```

### Patches oficiais no Kernel Linux (upstream)

Status dos patches submetidos ao kernel Linux:
- **Input (`xpad` v3 — ✅ Aceito e aplicado por Dmitry Torokhov em `dtor/input`):** [kernel-patch/0001-Input-xpad-add-GameSir-Tegenaria-Lite-support-v3.patch](kernel-patch/0001-Input-xpad-add-GameSir-Tegenaria-Lite-support-v3.patch)
- **Input (`xpad` UAF fix — ✅ Aceito e aplicado em `dtor/input` + `Cc: stable`):** [kernel-patch/0001-Input-xpad-stop-output-URB-on-probe-error-path.patch](kernel-patch/0001-Input-xpad-stop-output-URB-on-probe-error-path.patch)
- **USB Core (`quirks` — ⏳ Enviado a `linux-usb`, aprovado pela Sashiko):** [kernel-patch/0001-USB-quirks-add-USB_QUIRK_RESET_RESUME-for-GameSir-Te.patch](kernel-patch/0001-USB-quirks-add-USB_QUIRK_RESET_RESUME-for-GameSir-Te.patch)

Veja detalhes técnicos e links das threads em [kernel-patch/README.md](kernel-patch/README.md).

---

## 🛠️ Solução 2 (Legado / Sem root): Daemon em C

Caso não queira ou não possa instalar um módulo DKMS no kernel, o daemon ultraleve em C continua disponível neste repositório — ele apenas mantém `/dev/input/by-id/*joystick*` aberto em background (`0.0%` CPU, ~1 MB RAM):

```bash
./install.sh     # instala e ativa o serviço systemd do usuário
./uninstall.sh   # remove o serviço e o binário
```

---

## 📄 Licença

* Código do daemon em userspace: **MIT License** ([LICENSE](LICENSE)).
* Driver/patch do kernel (`kernel-patch/xpad.c` e `.patch`): **GPL-2.0-or-later** (mesma licença do driver `xpad` do kernel Linux).
