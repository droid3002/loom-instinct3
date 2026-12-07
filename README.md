# DOOM — Garmin Instinct 3 Solar & Forerunner 745 (Connect IQ watch app)

A Connect IQ watch app that brings a Doom-like experience to:
- **Garmin Instinct 3 Solar** (black & white Memory-In-Pixel display, 176x176)
- **Garmin Forerunner 745** (64-color round display, 240x240)

Written entirely in Monkey C for the Connect IQ SDK.

## Important: what this is (and isn't)

Connect IQ apps run Monkey C bytecode on the watch — the SDK does not allow
compiling arbitrary C code, and apps have no general file-system access, so the
original id Tech 1 engine cannot be loaded with a real DOOM WAD on this
platform. This port is therefore a **Doom-inspired raycasting engine**
(Wolf3D/Doom style: tile map, player, hitscan shooting, doors, enemies)
written from scratch in Monkey C, with device-specific rendering for each
platform's display capabilities.

## Device-Specific Features

| Feature | Instinct 3 Solar | Forerunner 745 |
|---------|------------------|----------------|
| Display | 176x176 B&W MIP | 240x240 round, 64-color |
| Rendering | Dithered B&W | Full color palettes |
| Color Settings | N/A | **8 built-in palettes** (Classic, Doom, Hell, Matrix, Cold, Sunset, Amber, RGB) |
| Menu Access | MENU button / hold UP | MENU button |
| Launcher Icon | 62x62 | 40x40 |

## Color Palettes (Forerunner 745 only)

The FR745 version includes a **Color Settings** menu (accessible from the pause menu → COLORS) with 8 built-in palettes:

| Palette | Description |
|---------|-------------|
| **Classic B&W** | Original black & white look |
| **Doom Brown** | Doom-style brown/gray walls, gold HUD |
| **Hell Red** | Red/orange hell theme, black enemies |
| **Matrix Green** | Green terminal aesthetic |
| **Cold Blue** | Ice/cyberpunk blue theme |
| **Sunset** | Purple/orange sunset colors |
| **Amber Mono** | Amber monochrome |
| **RGB Test** | Full color test pattern |

Your selection is saved persistently via `Application.Storage`.

## Controls

| Action | Instinct 3 | Forerunner 745 |
|--------|------------|----------------|
| Move forwards | **UP** | **UP** |
| Move backwards | **DOWN** (no turn selected) | **DOWN** (no turn selected) |
| Turn 10° | **BACK** to pick direction, then **DOWN** | **DOWN** (with turn selected) |
| Fire | **SELECT** (GPS) | **ENTER** (select button) |
| Open door | **LIGHT** / hold DOWN | **DOWN** (hold) |
| In-game menu | **MENU button** / hold UP | **MENU button** |
| Color menu | N/A | Pause menu → COLORS |
| Quit | Pause menu → QUIT | Pause menu → QUIT |

HUD shows turn direction, HP and AMMO at bottom of screen (safe zone).

## Instinct 3 runtime findings (firmware 14.15 / CIQ 6.0.2)

These were established by pushing probe apps to the simulator and watching the
stack traces — all are why the first versions crashed on launch:

1. **Watchdog**: a callback that runs too long (e.g. naive 0.06-step ray
   marching over all 88 columns) is killed with
   `Watchdog Tripped Error - Code Executed Too Long`. The renderer therefore
   uses DDA grid traversal (max 32 grid crossings/ray) and 2px wall slices.
2. **`Dc.drawText` signature is `(x, y, font, text, justification)`** — the
   text draws in the current foreground color (`setColor`); there is no color
   parameter.
3. **Every built-in `Graphics.FONT_*` constant (bitmap `FONT_SMALL` etc. AND
   `FONT_SYSTEM_*`) throws an uncatchable `Invalid Font Specified` at runtime
   on Instinct 3.** `Graphics.getVectorFont` is also unavailable on this
   device (it is `@since 4.2.1` but absent from the Instinct 3 device API
   binding). The app therefore ships **custom bitmap fonts** as Connect IQ
   font resources (`resources/fonts`, BMText format): a 6x9 px mono font for
   the HUD and a 2x version for the menu. They load via
   `Ui.loadResource(Rez.Fonts.DoomSmall/DoomBig)` and are rejected nowhere —
   this is the only working text API found on the device.
   `tools/genfont.py` (PIL) regenerates the font resources.
4. **Key codes on Instinct 3** (runtime values):
   `KEY_UP=13, KEY_DOWN=8, KEY_ENTER=4, KEY_START=18, KEY_ESC=5,
   KEY_LIGHT=1, KEY_MENU=7`. Button taps arrive as a single
   `PRESS_TYPE_ACTION` event (`getType()==2`), not DOWN/UP pairs, so the
   hold timer is armed only on `PRESS_TYPE_DOWN` — arming it on ACTION
   popped the menu 600ms after every press. `mtMinApiLevel` is 4.2.1 in
   `manifest.xml` (3.2.0 downlevels symbols away and made `KeyCode`-typed
   params reject the constants).

## Project layout

```
manifest.xml        Connect IQ manifest (product id, min API level)
monkey.jungle       Jungle build config (device-specific resource paths)
build.settings      CIQ Studio project settings
source/
  DoomApp.mc        App.AppBase entry point
  DoomView.mc       View, render loop, input, in-game menu, color menu
  DoomDelegate.mc   InputDelegate: key handling + hold detection
  DoomEngine.mc     Raycasting engine: map, player, movement, shooting, doors
  ColorSettings.mc  Palette management & persistent storage
resources/
  drawables/        Instinct 3 launcher icon (62x62)
  strings/          app name
  fonts/            custom bitmap fonts (BMText) — only text API on Instinct 3
resources-fr745/
  drawables/        FR745 launcher icon (40x40)
tools/
  genfont.py        regenerates resources/fonts with PIL (embedded bitmap
                    font -> BMText fnt + atlas png, 1x and 2x)
store-art/
  cover_loom.png    Connect IQ Store cover (500x500, hell/blood theme)
  screen_idk.png    Connect IQ Store shot
bin/                build outputs (.prg/.iq) — gitignored
```

## Signing keys

`developer_key4096.der` / `.pem` are **not** in the repository — see
[BUILD.md](BUILD.md) ("Developer keys") to generate your own before building.

## Build & run

You need the Garmin Connect IQ SDK installed (`monkeyc`, `monkeydo`, and a
developer key `developer_key.der`). Device definitions must be installed at
`~/.Garmin/ConnectIQ/Devices/`.

You need the Garmin Connect IQ SDK installed (`monkeyc`, `monkeydo`, and a
developer key `developer_key.der`). Device definitions must be installed at
`~/.Garmin/ConnectIQ/Devices/`.

```bash
cd /home/arturo/garmin/doom-instinct3
export PATH=/path/to/connectiq-sdk-9.2.0/bin:$PATH
export CONNECT_IQ_DEVICES_HOME=~/.Garmin/ConnectIQ/Devices
```

### Build for Instinct 3 Solar

```bash
# 1. Build the PRG (sideload-ready, signed) — uses the 4096-bit key
monkeyc -d instinct3solar45mm -f monkey.jungle -o bin/Doom.prg -y developer_key4096.der -w

# 2. Run in the Connect IQ simulator
connectiq &                       # start the simulator (needs X11 display)
monkeydo bin/Doom.prg instinct3solar45mm

# 3. Build .iq for Connect IQ Store (multi-device)
monkeyc -e -r -o bin/Doom_i3.iq -f monkey.jungle -y developer_key4096.der -w -d instinct3solar45mm
```

### Build for Forerunner 745

```bash
# 1. Build the PRG (sideload-ready, signed)
monkeyc -d fr745 -f monkey.jungle -o bin/Doom_fr745.prg -y developer_key4096.der -w

# 2. Run in the Connect IQ simulator
connectiq &
monkeydo bin/Doom_fr745.prg fr745

# 3. Build .iq for Connect IQ Store
monkeyc -e -r -o bin/Doom_fr745.iq -f monkey.jungle -y developer_key4096.der -w -d fr745
```

### Device IDs

| Device | Product ID | Screen | Colors | API Level |
|--------|------------|--------|--------|-----------|
| Instinct 3 Solar 45/50mm | `instinct3solar45mm` | 176×176 B&W MIP | 2 (B&W) | 5.1 |
| Forerunner 745 | `fr745` | 240×240 round | 64 | 3.0 |

The manifest includes both products with `minApiLevel="3.0.0"`.

### Building the .iq for the Connect IQ Store

```bash
# Multi-device .iq (both devices)
monkeyc -e -r -o bin/Doom_multi.iq -f monkey.jungle -y developer_key4096.der -w
```

**Important:** The Connect IQ SDK's `.iq` export requires a **4096-bit RSA key**.
Generate it with:

```bash
openssl genrsa -out developer_key4096.pem 4096
openssl pkcs8 -topk8 -in developer_key4096.pem -outform DER -nocrypt -out developer_key4096.der
```

A 2048-bit key works for `.prg` sideloading but the `.iq` export will fail
with "Failed to extract developer signature for export" unless you use 4096-bit.

## Notes

- Monkey C is duck-typed; all locals and members use `var`, instance access via
  `me`/`self`. If your SDK enforces strict typing (`monkeyc -l`), add `as`
  type annotations where needed.
- Long-press detection uses `ButtonEventArgs.isLongPress` guarded by a
  try/catch fallback; on SDK builds without it, holds fall back to plain
  presses (DOWN-hold still opens doors via the timer-free path — actually it
  goes through `isLongPress` too; see `isLongPress()` in DoomView.mc).
- `Ui.popView(Ui.SLIDE_IMMEDIATE)` on the base view terminates the app on
-device ("backing out of the base page"); in the simulator use the simulator's
  stop/kill button.
