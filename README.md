# ESPHome mmWave Presence Sensor Case

A minimal, tool-free snap case for the **Seeed XIAO ESP32-C6** stacked on the **Seeed 24 GHz mmWave for XIAO** (HLK-LD2410B), plus a ready-made **ESPHome** config for Home Assistant. Unlike a PIR, the radar detects people who are sitting still. It looks through a 0.8 mm window in the front of the case.

![Compact version](renders/compact_01_front.png)

| Compact | Battery |
|---|---|
| ![](renders/compact_03_exploded.png) | ![](renders/battery_03_exploded.png) |
| 28.3 × 36 × 22.1 mm | 86 × 36 × 22.1 mm, with a bay for a 102050 LiPo |

## What's here
| Folder | Contents |
|---|---|
| [`print_files/`](print_files) | STLs and ready-to-print 3MFs for both versions, already in print orientation |
| [`source/`](source) | `xiao_mmwave_enclosure.scad`, the OpenSCAD source for every part |
| [`firmware/`](firmware) | `mmwave-presence.yaml` (ESPHome) and [`SETUP.md`](firmware/SETUP.md) (Wi-Fi and Home Assistant setup) |
| [`renders/`](renders) | 3000 × 2000 renders: assembled, exploded, cradle, stack and print plate |

## Parts
- [Seeed Studio XIAO ESP32-C6](https://www.seeedstudio.com/Seeed-Studio-XIAO-ESP32C6-p-5884.html) ([wiki](https://wiki.seeedstudio.com/xiao_esp32c6_getting_started/))
- [Seeed Studio 24 GHz mmWave for XIAO](https://www.seeedstudio.com/Seeed-Studio-24GHz-mmWave-for-XIAO-p-5830.html) ([wiki](https://wiki.seeedstudio.com/mmwave_for_xiao_to_ha_bt/))
- **Female headers:** two 1×7 2.54 mm, **6.6 mm tall**, on the XIAO underside. Standard 8.5 mm sockets are too tall.
- **Male headers:** two 1×7 2.54 mm on the radar board, plastic on the back, short tails through to the antenna side ([Seeed 7-pin male headers](https://www.seeedstudio.com/XIAO-Series-7-Pin-Male-Header-5-pcs-p-5460.html)).
- **Stack height:** with the headers mated, it should measure **16.6 mm** from the top of the XIAO's USB-C to the radar-side header tails.
- **Battery version only:** a 3.7 V **102050** LiPo (about 1000 mAh, 50 × 20 × 10 mm) **with a protection circuit**, soldered to the XIAO's BAT+/BAT− pads. Check the polarity before soldering. The radar draws about 80 mA, so expect roughly half a day per 1000 mAh. USB-C power is the intended setup.

![The board stack](renders/stack_03_separated.png)

## Printing
Tested on a Bambu Lab P1S.
- **Material:** PLA or PETG. **No** carbon-fibre, metal-filled or other conductive filament: it blocks the radar.
- **Supports:** none. Shell front face down, lid outer face down, as in the files.
- **Settings:** 0.4 mm nozzle; 0.2 mm layers; 3–4 walls; 15–20 % infill.

![Print plate](renders/compact_06_print_plate.png)

## Assembly
1. Drop the stack straight into the shell, radar down, USB-C toward the port. Press until the radar sits on the four corner shelves; crush ribs hold it with no screws.
2. Press the lid in until both long edges click. To open it, use the fingernail notch inside the end wall.
3. Mount with double-sided foam tape, at least 1–2 m away from PCs, fans and anything that moves or vibrates.

![Cradle](renders/compact_04_open_with_stack.png)

## Firmware
`firmware/mmwave-presence.yaml` contains no Wi-Fi details or keys:
- **Flash it:** add it to your ESPHome Device Builder and install.
- **Wi-Fi setup:** use Home Assistant's **Improv via BLE**, the **mmWave Presence Setup** hotspot, or [web.esphome.io](https://web.esphome.io).
- **Home Assistant:** discovers it automatically.
- **Entities:**
  - presence, moving and still targets, distances and energies;
  - Wi-Fi signal, IP address and uptime;
  - radar timeout, maximum distance gates and per-gate sensitivity;
  - restart and factory-reset buttons.
- **Radar link:** UART at **9600 baud**; Seeed ships the module at 9600, not the LD2410's usual 256000. Radar TX → D2 (GPIO2), radar RX → D3 (GPIO21).

See [`firmware/SETUP.md`](firmware/SETUP.md) for step-by-step setup.

## Customizing
In `source/xiao_mmwave_enclosure.scad`:
- `battery_on`: `true` for the battery case, `false` for the compact case.
- `stack_tot`: your measured stack height.
- `lid_fit`: lid tightness, in mm per side.
- `crush`: how hard the crush ribs grip the board.
- `shelf_drop`: moves the stack toward or away from the USB-C port.

```
openscad -D battery_on=false -D 'part="shell"' -o shell.stl source/xiao_mmwave_enclosure.scad
```

## Credits
- **Seeed Studio:** XIAO ESP32-C6 and 24 GHz mmWave for XIAO STEP models, from Seeed's product and wiki pages. Used for fit checks and renders; not included in this repository.
- **KiCad Libraries:** PinHeader_1x07_P2.54mm_Vertical and PinSocket_1x07_P2.54mm_Vertical 3D models, CC BY-SA 4.0 ([kicad-packages3D](https://gitlab.com/kicad/libraries/kicad-packages3D)).
- **Hi-Link:** HLK-LD2410B radar.
- **ESPHome:** [esphome.io](https://esphome.io), including the `ld2410`, `esp32_improv` and `improv_serial` components.
- **Tools:** modelled in [OpenSCAD](https://openscad.org); rendered in [Blender](https://www.blender.org) (Cycles).
- **Styling:** inspired by SONOFF's minimal smart-home sensors. Not affiliated with or endorsed by SONOFF/ITEAD, Seeed Studio or Hi-Link.

## License
[CC BY-SA 4.0](LICENSE).
