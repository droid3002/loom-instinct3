# Loom — a DOOM-style raycaster for Garmin watches

Loom is a from-scratch Monkey C raycasting game for Garmin Connect IQ. One
codebase and one manifest build for all supported watches:

- **Garmin Instinct 2** — 176×176 black-and-white MIP display, 98 KB watch-app limit
- **Garmin Instinct 3 Solar 45/50 mm** — 176×176 black-and-white MIP display
- **Garmin Forerunner 745** — 240×240 round, 64-color display

The Instinct builds use dithered black-and-white rendering. The Forerunner 745
adds eight selectable color palettes while retaining the same game and controls.

## What this is (and isn't)

Connect IQ runs Monkey C bytecode on the watch. It cannot compile arbitrary C
and does not expose the general file system, so the original id Tech 1 engine
and a real DOOM WAD cannot be loaded here. Loom is instead a **Doom-inspired
raycasting engine** written in Monkey C: a tile map, DDA wall casting, distance
shading, sprites, hitscan shooting, doors, a HUD, and an in-game menu.

## Device support

| Feature | Instinct 2 | Instinct 3 Solar | Forerunner 745 |
|---|---|---|---|
| Display | 176×176 B&W MIP | 176×176 B&W MIP | 240×240 round, 64 colors |
| Rendering | Dithered B&W | Dithered B&W | Color palettes |
| Palette menu | — | — | **8 palettes** |
| Pause menu | RESUME / QUIT | RESUME / QUIT | RESUME / QUIT / COLORS |
| Launcher icon | 62×62 | 62×62 | 40×40 |
| Product ID | `instinct2` | `instinct3solar45mm` | `fr745` |

`instinct3solar45mm` covers both the 45 mm and 50 mm Instinct 3 Solar.

## Color palettes (Forerunner 745)

Open the pause menu and choose **COLORS**:

| Palette | Description |
|---|---|
| **Classic B&W** | Original high-contrast black-and-white look |
| **Doom Brown** | Brown walls with a gold HUD |
| **Hell Red** | Red and orange hell theme |
| **Matrix Green** | Green terminal aesthetic |
| **Cold Blue** | Blue ice/cyberpunk theme |
| **Sunset** | Purple and orange sunset colors |
| **Amber Mono** | Amber monochrome |
| **RGB Test** | Full-color channel test pattern |

The selected palette is stored with `Toybox.Application.Storage` and restored
on the next launch. Black-and-white devices do not show the COLORS entry and
start with the Classic B&W palette.

## Controls

| Action | Button |
|---|---|
| Move forward | **UP** |
| Turn 10° / move backward | **DOWN** (turns when a direction is selected, otherwise moves back) |
| Select turn direction | **BACK** |
| Fire | **SELECT/GPS** or **START/ENTER** |
| Open door | **LIGHT**, or hold **DOWN** |
| Pause / resume | **MENU**, or hold **UP** on devices without a separate MENU event |
| Pause menu selection | **UP / DOWN**, then **ENTER** |
| Back out of a menu | **BACK** or **MENU** |
| Quit | Pause menu → **QUIT** |

BACK never exits the app directly: in game it cycles the turn direction, and in
a menu it returns to the previous menu level. Closing the pause menu resumes
the game.

The HUD keeps the turn indicator above the view and HP/AMMO below it, inside
the safe area of the Instinct bezel and the Forerunner's round display. Wall
and sprite colors still fade with distance through the renderer's dithering.

## Build and install

See [BUILD.md](BUILD.md) for SDK setup, signing keys, per-device `.prg` builds,
simulator use, and the multi-device `.iq` export.

Quick build of all three test binaries:

```bash
export PATH=/path/to/connectiq-sdk-9.2.0/bin:$PATH
export CONNECT_IQ_DEVICES_HOME=~/.Garmin/ConnectIQ/Devices
for device in instinct2 instinct3solar45mm fr745; do
    monkeyc -d "$device" -f monkey.jungle \
        -o "bin/Loom_${device}.prg" -y developer_key4096.der -w
done
```

## Project layout

```text
manifest.xml        Connect IQ manifest: one application, three products
monkey.jungle       Jungle build config and FR745 resource override
build.settings      Connect IQ Studio project metadata
source/
  DoomApp.mc        App.AppBase entry point
  DoomView.mc       View, render loop, HUD, pause/color menus
  DoomDelegate.mc   InputDelegate: key handling and hold detection
  DoomEngine.mc     Raycaster: map, movement, shooting, doors, sprites
  ColorSettings.mc  Palettes and persistent selection
resources/
  drawables/        Shared 62×62 launcher icon
  strings/          App display name
  fonts/            Custom DoomSmall/DoomBig bitmap fonts (BMText)
resources-fr745/
  drawables/        FR745 40×40 launcher icon override
tools/
  genfont.py        Regenerates the custom bitmap fonts
store-art/          Connect IQ Store artwork
```

## Implementation notes

- **DDA raycasting** keeps each ray to at most 32 grid crossings, with 2-pixel
  wall columns to stay inside the watch watchdog limit.
- **Custom bitmap fonts** are used instead of built-in `Graphics.FONT_*`
  constants, which can fail at runtime on the Instinct firmware.
- **One palette is constructed at a time.** Building all eight dictionaries
  during launch wastes memory on the Instinct 2's 98 KB limit.
- **Palette dictionaries use symbol keys** (`:bg`, `:wallNear`, ...). Callers
  index them with symbols, so string keys would return `null` at runtime.
- **Palette names use `String.equals()`.** In Monkey C, `==` on separate string
  values does not reliably compare their contents.
- **`Toybox.Application.Storage` uses its static API** on these firmware
  versions; `Storage.getInstance()` is not available on the older targets.
- **The FR745 resource path lists `resources` first** and `resources-fr745`
  second, so the device-specific 40×40 icon correctly overrides the shared one.
- **`minApiLevel="3.0.0"`** is required for the older Forerunner 745 and
  Instinct 2 APIs while still building for the Instinct 3.

## License

GPL-3.0. You may copy, use, and modify the project with attribution, but
derivative distributions must remain under GPL-3.0. See [LICENSE.md](LICENSE.md).
