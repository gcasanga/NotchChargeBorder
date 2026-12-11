# NotchChargeBorder

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-gcasanga-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/gcasanga)

![NotchChargeBorder Preview](screenshots/preview.png)

A lightweight, native macOS menu bar app that draws a live, glowing battery charging progress line tracing around your MacBook's notch (or floating pill) — inspired by Dynamic Island music progress borders.

Automatically localizes its menu bar UI to **English** or **Spanish** based on your macOS system language.

---

## English

### Features

- **Adaptive Notch Geometry (All MacBooks & Resolutions):** Dynamically reads your display's hardware notch cutout using `NSScreen.safeAreaInsets.top`, `auxiliaryTopLeftArea`, and `auxiliaryTopRightArea`, calculating proportional top concave ears and concentric bottom corners so the glowing stroke hugs the outer silhouette across **MacBook Air 13"/15"**, **MacBook Pro 14"/16" (M1–M5)**, and any scaled resolution. Automatically falls back to a floating **Pill** on non-notched displays.
- **Color-Coded Charging Progress:**
  - **0% – 10%:** Red (`#FF453A`)
  - **11% – 60%:** Yellow (`#FFD60A`)
  - **61% – 99%:** Green (`#30D158`)
- **Smart Visibility:** Shows **only while actively charging below 100%**. Automatically hides as soon as you unplug the charger, charging pauses (e.g., Optimized Battery Charging), or the battery hits 100%.
- **Non-Intrusive & Click-Through:** Uses a borderless transparent overlay with `ignoresMouseEvents = true`, no Dock icon (`LSUIElement`), and zero background polling (event-driven via macOS `IOKit`).
- **Menu Bar Controls (`⚡`):**
  - **Preview Colors:** Test `8% (Red)`, `45% (Yellow)`, `82% (Green)`, or return to `Live (Real Battery)`.
  - **Shape:** `Notch (Adaptive)` or `Pill (Floating Island)`.
  - **Fit to Notch / Island:** Presets for `Auto (Physical Notch)` or wider `DynamicLake` island widths (`+56 pt`, `+100 pt`, `+140 pt`), plus fine-tuning (`±2 pt` / `±10 pt` width, `±1 pt` height, `±1 pt` corner radius) and **Reset to Auto Fit**.
  - **Line Thickness:** Thin (`2.0 pt`), Medium (`3.0 pt`), Bold (`4.5 pt`).
  - **Progress Direction:** `Left → Right` or `Symmetric from Center`.
  - **Visual Style:** `Liquid Glass (Diffused)` *(default)* with multi-layered soft halo & pearlescent specular ribbon, or `Crisp Neon`.
  - **Continuous Charging Animation:** Smooth repeating energy sweep filling from 0% up to your current charge level (toggleable ON/OFF).
  - **Neon Glow:** Toggle subtle pulsing glow on/off.
  - **Hide in Full Screen & During Video Playback:** Automatically hides in native or borderless full-screen apps/games and whenever video playback is active in Safari, Chrome, Arc, Brave, Firefox, VLC, IINA, QuickTime, Apple TV, etc. (no Accessibility or Screen Recording permissions required).

### Requirements

- **macOS 13.0 (Ventura) or later** (Universal binary: Apple Silicon `arm64` & Intel `x86_64`).
- **No special permissions required** (does not need Accessibility, Screen Recording, or Network access).
- **To build from source:** Xcode Command Line Tools (`xcode-select --install`).

### Installation & Usage

1. Download `NotchChargeBorder-1.0.0.zip` from [Releases](https://github.com/gcasanga/NotchChargeBorder/releases).
2. Unzip and move `NotchChargeBorder.app` to `/Applications`.
3. Open `NotchChargeBorder.app`.
   > **Note (Gatekeeper / unsigned binary):** Because this open-source app is ad-hoc signed rather than notarized with a paid Apple Developer ID, on first launch macOS may warn about an unidentified developer. Right-click `NotchChargeBorder.app` → **Open**, or run:
   > ```bash
   > xattr -dr com.apple.quarantine /Applications/NotchChargeBorder.app
   > open /Applications/NotchChargeBorder.app
   > ```
4. *(Optional)* To launch automatically on login: **System Settings → General → Login Items & Extensions → Open at Login → `+` → `NotchChargeBorder.app`**.

### Build from Source

```bash
git clone https://github.com/gcasanga/NotchChargeBorder.git
cd NotchChargeBorder
./build.sh
open NotchChargeBorder.app
```

---

## Español

### Características

- **Geometría adaptativa para cualquier MacBook:** Detecta automáticamente el tamaño exacto del notch de tu pantalla mediante `NSScreen.safeAreaInsets.top`, `auxiliaryTopLeftArea` y `auxiliaryTopRightArea`, calculando de forma proporcional las curvas cóncavas superiores ("orejas" del notch) y las esquinas inferiores concéntricas para que la línea abrace el borde exterior real del notch en **MacBook Air 13"/15"**, **MacBook Pro 14"/16" (M1–M5)** y cualquier escala de resolución. En pantallas sin notch cambia automáticamente a modo **Pill (isla flotante)**.
- **Colores según el porcentaje de carga:**
  - **0% – 10%:** Rojo (`#FF453A`)
  - **11% – 60%:** Amarillo (`#FFD60A`)
  - **61% – 99%:** Verde (`#30D158`)
- **Visibilidad inteligente:** Solo aparece **mientras el Mac está cargando por debajo del 100%**. Se oculta automáticamente al desconectar el cargador o al llegar al 100%.
- **No intrusiva:** Overlay transparente que deja pasar todos los clics (`ignoresMouseEvents = true`), sin icono en el Dock (`LSUIElement`) y basada en eventos de `IOKit` (consumo mínimo de CPU).
- **Controles desde la barra de menú (`⚡`):**
  - **Probar colores:** vista previa instantánea al `8%` (Rojo), `45%` (Amarillo) y `82%` (Verde), o volver al modo en vivo.
  - **Forma:** `Notch (adaptativo)` o `Pill (isla flotante)`.
  - **Ajustar al notch / isla:** presets `Auto (Notch físico)` o anchos de `DynamicLake` (`+56 pt`, `+100 pt`, `+140 pt`), más ajuste fino de ancho (`±2 pt` / `±10 pt`), alto (`±1 pt`), curvatura (`±1 pt`) y restablecer a automático.
  - **Estilo visual:** `Liquid Glass (difuminado)` *(por defecto)* con halo translúcido multicapa y núcleo cristalino, o `Neón nítido`.
  - **Grosor de línea, dirección** (*Izquierda → Derecha* o *Simétrico desde el centro*), **Animación de carga continua** (barrido luminoso constante hasta el porcentaje actual) y **Brillo neón (Glow)**.
  - **Ocultar en pantalla completa y al reproducir vídeos:** se oculta automáticamente en apps/juegos a pantalla completa y mientras reproduces vídeos en Safari, Chrome, Arc, Brave, Firefox, VLC, IINA, QuickTime, Apple TV, etc. (sin permisos de Accesibilidad ni Grabación de pantalla).

### Requisitos

- **macOS 13.0 (Ventura) o superior** (binario universal: Apple Silicon `arm64` e Intel `x86_64`).
- **No requiere permisos especiales** (no necesita Accesibilidad, Grabación de pantalla ni acceso a red).
- **Para compilar desde el código fuente:** Xcode Command Line Tools (`xcode-select --install`).

### Instalación y uso

1. Descarga `NotchChargeBorder-1.0.0.zip` desde [Releases](https://github.com/gcasanga/NotchChargeBorder/releases).
2. Descomprímelo y mueve `NotchChargeBorder.app` a `/Applications`.
3. Abre `NotchChargeBorder.app`.
   > **Nota (Gatekeeper):** Al ser una app open source sin notarización de pago de Apple Developer, la primera vez macOS puede avisar de desarrollador no verificado. Haz clic derecho → **Abrir**, o ejecuta en Terminal:
   > ```bash
   > xattr -dr com.apple.quarantine /Applications/NotchChargeBorder.app
   > open /Applications/NotchChargeBorder.app
   > ```
4. *(Opcional)* Para que arranque al iniciar sesión: **Ajustes del Sistema → General → Ítems de inicio de sesión → Abrir al iniciar sesión → `+` → `NotchChargeBorder.app`**.

### Compilar desde código fuente

```bash
git clone https://github.com/gcasanga/NotchChargeBorder.git
cd NotchChargeBorder
./build.sh
open NotchChargeBorder.app
```

---

## Companion Plugin

Looking for an official DynamicLake plugin with Ring + Percentage inside the Dynamic Island, Sneak Peek, Extra Live Activity, and Lake? Check out [DynamicLakeBatteryCharge](https://github.com/gcasanga/DynamicLakeBatteryCharge).

## Support / Apoyar

If you find this project useful, consider supporting its development:

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-gcasanga-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/gcasanga)

## License

MIT © [gcasanga](https://github.com/gcasanga)
