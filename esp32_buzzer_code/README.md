# ESP32 Buzzer Controller

Arduino code for ESP32 to receive Bluetooth commands from the Flutter whistle app.

## Quick Start

### Recommended: Arduino IDE (Easiest)
- **File**: `esp32_buzzer_code.ino`
- **Setup time**: 30-60 minutes (complete implementation)
- **Difficulty**: Beginner-friendly
- **Documentation**: Step-by-step guides provided

---

## Documentation

| Guide | Purpose | When to Use |
|-------|---------|-------------|
| **IMPLEMENTATION_GUIDE.md** | **Complete step-by-step implementation** | Start here! |
| **ESP32_SETUP_GUIDE.md** | Detailed Arduino IDE setup & troubleshooting | Reference when needed |
| **README.md** | This file - Quick overview | Quick reference |

---

## Quick Start

1. **Open Arduino IDE**
2. **Install ESP32 Board Support**
   - File → Preferences → Additional Board Manager URLs
   - Add: `https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json`
   - Tools → Board → Boards Manager → Search "ESP32" → Install

3. **Upload Code**
   - Open `esp32_buzzer_code.ino`
   - Select Board: "ESP32 Dev Module" (or your specific ESP32 board)
   - Select Port: (your ESP32 COM port)
   - Click Upload

4. **Pair with Android**
   - Android Settings → Bluetooth
   - Look for "RefereeWhistle"
   - Pair (PIN: 1234 if needed)

5. **Launch Flutter App**
   - App will auto-connect to paired ESP32
   - Touch screen to activate buzzer

---

## Hardware Requirements

- ESP32 Development Board (any variant with Bluetooth)
- Active buzzer (5V) OR Passive buzzer with driver circuit
- Jumper wires
- Optional: NPN transistor (2N2222 or similar) for high-current buzzers
- Optional: 1K resistor for transistor base

## Wiring

### Simple (for low-current active buzzer):
```
ESP32 GPIO 23 → Buzzer (+)
ESP32 GND     → Buzzer (-)
```

### With Transistor Driver (for high-current or loud buzzers):
```
ESP32 GPIO 23 → 1K Resistor → Transistor Base
Transistor Collector → Buzzer (+)
Transistor Emitter → GND
5V → Buzzer (-)
```

## Expected Performance

- **Latency**: 25-60ms from phone tap to buzzer activation
- **Range**: Up to 10 meters (typical Bluetooth range)
- **Connection**: Persistent (stays connected while app is open)

## Troubleshooting

See detailed troubleshooting section in the `.ino` file comments.

## Protocol

Simple single-byte protocol:
- `0x01` = Buzzer ON
- `0x00` = Buzzer OFF

No acknowledgment needed (fire-and-forget for minimal latency).
