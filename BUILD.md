# Building Loom for Garmin Connect IQ

Loom builds for three products from one manifest and one source tree:

| Product ID | Device | Display |
|---|---|---|
| `instinct2` | Instinct 2 / Solar / Dual Power | 176×176 B&W |
| `instinct3solar45mm` | Instinct 3 Solar 45 mm / 50 mm | 176×176 B&W |
| `fr745` | Forerunner 745 | 240×240 round color |

## Prerequisites

- Garmin Connect IQ SDK 9.2.0 or later (`monkeyc`, `monkeydo`, `connectiq`)
- Device definitions in `~/.Garmin/ConnectIQ/Devices/`
- A developer signing key

Install the device definitions if the SDK did not include them:

```bash
mkdir -p ~/.Garmin/ConnectIQ/Devices
tar -xzf devices.tar.gz -C ~/.Garmin/ConnectIQ/Devices
```

Put the SDK tools on `PATH`:

```bash
export PATH=/path/to/connectiq-sdk-9.2.0/bin:$PATH
export CONNECT_IQ_DEVICES_HOME=~/.Garmin/ConnectIQ/Devices
```

## Developer keys

A key is required for signing. Generate a 4096-bit RSA key for both `.prg` and
Connect IQ Store `.iq` builds:

```bash
openssl genrsa -out developer_key4096.pem 4096
openssl pkcs8 -topk8 -in developer_key4096.pem -outform DER -nocrypt \
    -out developer_key4096.der
```

The `.iq` exporter requires a 4096-bit key. A 2048-bit key can build a `.prg`
but fails `.iq` export with `Failed to extract developer signature for export`.
Never commit private keys; the repository `.gitignore` excludes `*.der` and
`*.pem`.

## Build a sideload-ready .prg

Build each watch separately because a `.prg` targets one device:

```bash
cd /path/to/loom-instinct3

for device in instinct2 instinct3solar45mm fr745; do
    monkeyc -d "$device" -f monkey.jungle \
        -o "bin/Loom_${device}.prg" \
        -y developer_key4096.der -w
done
```

Expected outputs:

```text
bin/Loom_instinct2.prg
bin/Loom_instinct3solar45mm.prg
bin/Loom_fr745.prg
```

`BUILD SUCCESSFUL` means the signed binary is ready to sideload to that watch.

For a canonical Instinct 3 binary:

```bash
monkeyc -d instinct3solar45mm -f monkey.jungle \
    -o bin/Loom.prg -y developer_key4096.der -w
```

## Build the multi-device .iq

The manifest lists all three products, so one export produces a store package
containing every supported device variant:

```bash
monkeyc -e -r -o bin/Loom_multi.iq \
    -f monkey.jungle -y developer_key4096.der -w
```

The SDK may report variants for several part numbers per product (for example,
Instinct 2 and Instinct 3 Solar SKUs). That is expected: the resulting `.iq`
contains the compiled app for every product declared in `manifest.xml`.

Upload the `.iq` at <https://developer.garmin.com/connect-iq/submit-an-app/>.
When publishing under a Garmin developer account, replace this locally
generated key with the Garmin-issued key and rebuild.

## Run in the simulator

Start the simulator once; it needs an X11 display:

```bash
connectiq &
```

Run a built `.prg` on the matching product:

```bash
monkeydo bin/Loom_instinct2.prg instinct2
monkeydo bin/Loom_instinct3solar45mm.prg instinct3solar45mm
monkeydo bin/Loom_fr745.prg fr745
```

On a headless machine, start a virtual display first:

```bash
Xephyr :99 -screen 400x400x16 &
DISPLAY=:99 connectiq &
DISPLAY=:99 monkeydo bin/Loom_fr745.prg fr745
```

`monkeydo` stays attached while the app runs. Stop it with `Ctrl+C` after
testing; the simulator keeps the app loaded.

## Project files

```text
manifest.xml                  One app, products instinct2 / instinct3solar45mm / fr745
monkey.jungle                 Build config and FR745 resource override
build.settings                Connect IQ Studio project metadata
source/
  DoomApp.mc                  App.AppBase entry point
  DoomView.mc                 View, HUD, pause menu, color menu, render loop
  DoomDelegate.mc             InputDelegate and hold detection
  DoomEngine.mc               Raycaster and game state
  ColorSettings.mc            Palettes and persisted selection
resources/
  drawables/                  Shared 62×62 launcher icon
  fonts/                      DoomSmall / DoomBig custom bitmap fonts
  strings/                    App display name
resources-fr745/
  drawables/                  40×40 FR745 launcher icon override
tools/genfont.py              Regenerates the bitmap fonts with PIL
bin/                          Local .prg / .iq outputs (gitignored)
```

## Build notes

- `minApiLevel="3.0.0"` is intentional. The Forerunner 745 and Instinct 2 use
  older Connect IQ runtimes, while the same source still compiles for the
  Instinct 3.
- The FR745 resource path is `resources;resources-fr745`. The shared resources
  come first and the device-specific 40×40 icon overrides the 62×62 icon.
- `ColorSettings.getPalette()` builds only the selected palette. Building all
  eight at once can exceed the Instinct 2's 98 KB watch-app memory budget.
- The compiler's `Cannot determine if container access is using container type`
  warnings are type-inference warnings from untyped Monkey C containers. They
  do not fail the build; the target devices execute the signed binaries.
- `Toybox.Application.Storage` is accessed through its static
  `getValue()`/`setValue()` methods for compatibility with the older devices.
- Bitmap fonts are required because built-in `Graphics.FONT_*` constants can
  fail at runtime on the Instinct firmware. Regenerate them with
  `python3 tools/genfont.py` if the atlas changes.
