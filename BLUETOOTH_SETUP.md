# Bluetooth ESP32 Setup Guide

## Overview

Your Flutter app has been converted from audio playback to Bluetooth communication with an ESP32 for minimal latency buzzer control.

**Expected Latency**: 25-60ms (compared to 100-300ms with audio)

## What Changed

### Removed
- Audio playback system (audioplayers package)
- Sound files (assets/sounds/)
- Audio-related code

### Added
- Bluetooth Classic (SPP) communication
- ESP32 connection management
- Fire-and-forget command protocol
- Connection status indicator
- Permission handling

## Setup Steps

### 1. ESP32 Setup (One-Time)

#### Upload Arduino Code
1. Open Arduino IDE
2. Install ESP32 board support:
   - File → Preferences → Additional Board Manager URLs
   - Add: `https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json`
   - Tools → Board → Boards Manager → Search "ESP32" → Install

3. Open `esp32_buzzer_code/esp32_buzzer_code.ino`
4. Select your ESP32 board (Tools → Board → "ESP32 Dev Module")
5. Select COM port (Tools → Port)
6. Click Upload (→ button)

#### Wire the Buzzer
**Simple setup** (active buzzer, low current):
```
ESP32 GPIO 23 → Buzzer (+)
ESP32 GND     → Buzzer (-)
```

**With transistor** (for louder/higher current buzzer):
```
ESP32 GPIO 23 → 1K Resistor → NPN Transistor Base
Transistor Collector → Buzzer (+)
Transistor Emitter → GND
5V or 3.3V → Buzzer (-)
```

### 2. Android Pairing (One-Time)

1. Make sure ESP32 is powered on (check Serial Monitor for "Bluetooth ready")
2. On Android device:
   - Settings → Bluetooth
   - Turn Bluetooth ON
   - Look for "RefereeWhistle" in available devices
   - Tap to pair (PIN: 1234 if asked, or pair without PIN)
3. Once paired, you're done! No need to stay in Bluetooth settings.

### 3. Run Flutter App

```bash
# On Android device/tablet
flutter run -d <device-id>

# Or if only one device connected
flutter run
```

The app will:
1. Request Bluetooth permissions (tap Allow)
2. Auto-search for paired "RefereeWhistle" device
3. Auto-connect (shows "Connected" in green at top)
4. Ready to use!

## Using the App

1. **Wait for "Connected" status** (green indicator at top)
2. **Touch anywhere on screen** → Buzzer activates immediately
3. **Release** → Buzzer stops immediately
4. **Rapid taps work** (0.1-0.2 second intervals)

## Protocol Details

Ultra-minimal for lowest latency:
- **0x01** = Buzzer ON
- **0x00** = Buzzer OFF
- Single byte commands (no parsing overhead)
- Fire-and-forget (no acknowledgment waiting)

## Troubleshooting

### "ESP32 not paired"
- Make sure ESP32 is powered on
- Check Serial Monitor shows "Bluetooth ready"
- Pair from Android Bluetooth settings first
- Restart app after pairing

### "Connection failed"
- ESP32 may be out of range (keep within 3-10 meters)
- Another device may be connected to ESP32
- Restart ESP32 (power cycle)
- Unpair and re-pair from Android settings

### "Bluetooth disabled"
- Enable Bluetooth in Android settings
- Grant Bluetooth permissions when app asks

### Buzzer doesn't activate
- Check wiring (GPIO 23 to buzzer)
- Verify buzzer polarity
- Check Serial Monitor on ESP32 for "Buzzer ON/OFF" messages
- Test buzzer directly with 3.3V to verify it works
- Try different buzzer (active buzzer recommended)

### High latency
- Keep phone close to ESP32 (<3 meters ideal)
- Check for obstructions between phone and ESP32
- Ensure ESP32 is not doing heavy processing (the provided code is optimized)
- Verify using Bluetooth Classic, not BLE

### Connection keeps dropping
- ESP32 may have power issues (use stable power supply)
- Interference from other Bluetooth devices
- Phone may be power-saving aggressively (disable battery optimization for app)

## Advanced Testing

### Test ESP32 Without Flutter App

Use a Serial Bluetooth Terminal app from Play Store:
1. Connect to "RefereeWhistle"
2. Send: `1` or `0x01` → Buzzer should turn ON
3. Send: `0` or `0x00` → Buzzer should turn OFF

### Check Latency

Serial Monitor will show timestamps:
- Touch phone → Check time until "Buzzer ON" message
- Should be 25-60ms total

## File Structure

```
reftoolkit2/
├── lib/
│   └── main.dart                    # Flutter app with Bluetooth
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml      # Bluetooth permissions
├── esp32_buzzer_code/
│   ├── esp32_buzzer_code.ino        # ESP32 Arduino code
│   └── README.md                    # ESP32 quick start
└── pubspec.yaml                     # Bluetooth dependencies
```

## Performance Comparison

| Method | Latency | Notes |
|--------|---------|-------|
| **Bluetooth + ESP32** | **25-60ms** | Current implementation |
| Audio (Android) | 100-300ms | Previous implementation |
| **Improvement** | **4-10x faster** | Much more responsive |

## Next Steps

1. Upload ESP32 code
2. Wire buzzer to GPIO 23
3. Pair ESP32 with Android
4. Run Flutter app
5. Test and enjoy minimal latency!

## Hardware Recommendations

**ESP32 Boards** (any will work):
- ESP32 DevKit V1
- ESP32-WROOM-32
- ESP-WROOM-32 Dev Board

**Buzzers**:
- Active buzzer 5V (easiest, loudest)
- Passive buzzer + PWM (for tone control)
- Piezo buzzer (loudest with amplifier)

**Optional**:
- NPN transistor (2N2222, BC547, etc.)
- 1K ohm resistor
- External 5V power supply for loud buzzer

## Support

For detailed ESP32 troubleshooting, see comments in `esp32_buzzer_code/esp32_buzzer_code.ino`.
