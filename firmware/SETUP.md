# mmWave Presence sensor: setup (ESPHome)

A presence sensor that knows when someone is in the room, even sitting still. It's a Seeed XIAO ESP32-C6 with a 24 GHz mmWave radar (HLK-LD2410B), running ESPHome. It comes with no Wi-Fi details, keys or passwords saved.

## 1. Power it

Plug it into any USB-C phone charger (1 A or more). The first time, it starts in setup mode.

## 2. Put it on your Wi-Fi (pick one)

- **Bluetooth, from Home Assistant (easiest):** if your HA has Bluetooth or a Bluetooth proxy, it shows a discovered device called **Improv via BLE**. Click **Configure**, pick your Wi-Fi and enter its password. The HA companion app on a phone can do the same.
- **Hotspot:** on your phone, join the Wi-Fi network **mmWave Presence Setup** (no password). A setup page opens; if it doesn't, browse to `192.168.4.1`. Choose your Wi-Fi and enter its password.
- **USB:** in Chrome or Edge, open https://web.esphome.io, click **Connect**, pick the serial port, then **Configure Wi-Fi**.

## 3. Add it to Home Assistant

Within a minute HA shows a new **ESPHome** device under **Settings → Devices & services → Discovered**, named **mmWave Presence** with a 6-character suffix. Click **Configure** and **Submit**; no encryption key is needed.

The main entity is the presence binary sensor, which reads **Detected** or **Clear**. It also has:
- moving and still targets, with their distances and strengths;
- Wi-Fi signal, IP address and uptime;
- radar settings: presence timeout, maximum distance, and per-zone sensitivity (G0–G8, hidden until you enable them).

## 4. Optional: manage it from your own ESPHome

To edit or update it, add `mmwave-presence.yaml` (in this folder) to your ESPHome Device Builder. Change `name:` to match the device as shown in HA (for example `mmwave-presence-1ace34`) and remove `name_add_mac_suffix`. Add your own `api: encryption: key:` and `ota: password:` if you want them, then click **Install → Wirelessly**. It has no OTA password, so your ESPHome can take it over.

## Starting over

Either press **Factory Reset** on the device page in HA, or plug it in and unplug it 5 times in quick succession. Both wipe the saved Wi-Fi and put it back in setup mode.

## Placement

Mount it 1–2 m or more away from PCs, fans and anything that moves or vibrates, which the radar can mistake for a person. It can also see a little through drywall. If a hallway or the next room triggers it, lower **Max Move Distance Gate** and **Max Still Distance Gate**: each step is 0.75 m.

## Security note

Until you add a key and an OTA password (step 4), anyone on your network can read the sensor or reflash it. That's normal for ESPHome "ready-made" devices, and safe on a home network you trust.
