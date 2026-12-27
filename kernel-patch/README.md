# Correção a nível de kernel (`drivers/input/joystick/xpad.c`)

Este diretório contém o patch oficial para o driver **`xpad`** do kernel Linux que resolve nativamente o loop de desconexão USB do **GameSir Tegenaria Lite (`0x3537:0x1093`)**, eliminando a necessidade do daemon em userspace.

## Causa raiz validada via `usbmon`

Testes controlados no hardware real (`3537:1093`, `bcdDevice 1.93`) com `usbmon` demonstraram que:
1. Sem nenhum processo abrindo `/dev/input/eventX` ou `/dev/input/jsX`, o `xpad` não submete o URB de interrupção (`xpad->irq_in` no `EP 2 IN`), fazendo o firmware do controle reiniciar o barramento USB a cada ~2 segundos.
2. Enviar apenas o pacote de controle *magic message* (`bRequest 0x01`, `wValue 0x0100`) e o comando de LED **não** evita o reset.
3. Manter `xpad->irq_in` submetido continuamente mantém o controle estável indefinidamente mesmo sem nenhum leitor em userspace; cancelar `xpad->irq_in` (`xpad_close()`) volta a causar o disconnect ~2 segundos depois.

## O que os patches fazem

Os patches upstream foram divididos por subsistema:

1. **`0001-Input-xpad-add-GameSir-Tegenaria-Lite-support-v3.patch`** (`drivers/input/joystick/xpad.c`) — **✅ Aceito e aplicado por Dmitry Torokhov em `dtor/input`**:
   - Adiciona `{ 0x3537, 0x1093, "GameSir Tegenaria Lite", 0, XTYPE_XBOX360, FLAG_ALWAYS_POLL }` à tabela `xpad_device[]`.
   - Armazena `u8 flags` diretamente em `struct usb_xpad` (convertendo também `delay_init` para `FLAG_DELAY_INIT`).
   - Introduz `FLAG_ALWAYS_POLL` (`BIT(1)`): omite `input_dev->open`/`close`, inicia o polling em `xpad_init_input()` e `xpad_resume()`, e encerra em `xpad_deinit_input()` e `xpad_suspend()`.
2. **`0001-Input-xpad-stop-output-URB-on-probe-error-path.patch`** (`drivers/input/joystick/xpad.c`) — **✅ Aceito e aplicado por Dmitry Torokhov em `dtor/input` (`Fixes: 4994cd8dadcf`, `Cc: stable`)**:
   - Corrige bug pré-existente desde 2007 chamando `xpad_stop_output(xpad)` antes de `xpad_deinit_output(xpad)` no caminho de erro do `xpad_probe()`, evitando UAF do URB `irq_out`.
3. **`0001-USB-quirks-add-USB_QUIRK_RESET_RESUME-for-GameSir-Te.patch`** (`drivers/usb/core/quirks.c`) — **⏳ Enviado a `linux-usb`**:
   - Adiciona `USB_QUIRK_RESET_RESUME` para `0x3537:0x1093`, resolvendo o travamento do firmware do controle após suspend/resume (S3).

*(Nota: o arquivo local `xpad.c` usado pelo DKMS inclui também `FLAG_RESET_RESUME` temporariamente para que o suspend/resume já funcione imediatamente sem precisar recompilar o `usbcore` do kernel da distro.)*

## Como compilar e carregar localmente

```bash
cd kernel-patch
make
sudo rmmod xpad
sudo insmod ./xpad.ko
```

*(O `Makefile` detecta automaticamente se o kernel foi compilado com Clang/LLVM via `CONFIG_CC_IS_CLANG=y`.)*

## Instalação persistente com DKMS (recomendada)

Para instalar como correção principal do sistema (carrega em todo boot e recompila automaticamente quando o kernel atualizar):

```bash
sudo ./kernel-patch/install-dkms.sh
```

Para remover o DKMS e voltar ao driver padrão do kernel:
```bash
sudo ./kernel-patch/uninstall-dkms.sh
```

## Submissão upstream ao kernel Linux

- **Input (`xpad` v3 — ✅ aplicado em `dtor/input`):** `https://lore.kernel.org/linux-input/20261226074602.10511-1-murilo.v.scolari@gmail.com/`
- **Input (`xpad_stop_output` fix — ✅ aplicado em `dtor/input` + `Cc: stable`):** `https://lore.kernel.org/linux-input/20261227023030.263389-1-murilo.v.scolari@gmail.com/`
- **USB Core (`quirks` — ⏳ em revisão):** `https://lore.kernel.org/linux-usb/20261224191407.166240-1-murilo.v.scolari@gmail.com/`

Comandos `git send-email` usados:

```bash
git send-email \
  --to="Dmitry Torokhov <dmitry.torokhov@gmail.com>" \
  --cc="linux-input@vger.kernel.org" \
  --cc="linux-kernel@vger.kernel.org" \
  kernel-patch/0001-Input-xpad-add-GameSir-Tegenaria-Lite-support-v3.patch

git send-email \
  --to="Dmitry Torokhov <dmitry.torokhov@gmail.com>" \
  --cc="linux-input@vger.kernel.org" \
  --cc="linux-kernel@vger.kernel.org" \
  kernel-patch/0001-Input-xpad-stop-output-URB-on-probe-error-path.patch

git send-email \
  --to="Greg Kroah-Hartman <gregkh@linuxfoundation.org>" \
  --cc="linux-usb@vger.kernel.org" \
  --cc="linux-kernel@vger.kernel.org" \
  kernel-patch/0001-USB-quirks-add-USB_QUIRK_RESET_RESUME-for-GameSir-Te.patch
```
