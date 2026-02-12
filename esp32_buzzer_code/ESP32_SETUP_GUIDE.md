# ESP32 Buzzer Controller - Arduino Setup Guide

Complete guide for setting up the ESP32 to receive Bluetooth commands from the Flutter app using Arduino IDE.

## Table of Contents

1. [Overview](#overview)
2. [Prerequisites](#prerequisites)
3. [Install Arduino IDE](#install-arduino-ide)
4. [Install ESP32 Board Support](#install-esp32-board-support)
5. [Hardware Requirements](#hardware-requirements)
6. [Wiring the Circuit](#wiring-the-circuit)
7. [Upload the Code](#upload-the-code)
8. [Pairing with Android](#pairing-with-android)
9. [Testing](#testing)
10. [Troubleshooting](#troubleshooting)
11. [Advanced Configuration](#advanced-configuration)

---

## Overview

This guide walks you through setting up an ESP32 microcontroller to act as a Bluetooth-controlled buzzer for the Flutter referee whistle app.

**What you'll achieve:**
- ESP32 listens for Bluetooth commands
- Flutter app connects via Bluetooth Classic (SPP)
- Touch screen → Buzzer activates in 25-60ms
- Release → Buzzer stops immediately

**Protocol:**
- `0x01` = Buzzer ON
- `0x00` = Buzzer OFF

---

## Prerequisites

### Required Hardware
- **ESP32 Development Board** (any variant with Bluetooth Classic)
  - ESP32-DevKitC (recommended)
  - ESP32-WROOM-32
  - NodeMCU-32S
  - Any ESP32 board (NOT ESP32-S2 or ESP32-C3 - these lack Bluetooth Classic)

- **Active Buzzer** (5V or 3.3V)
  - Recommended: 5V active buzzer for loudest sound
  - Alternative: Passive buzzer (requires PWM)

- **USB Cable** (USB-A to Micro-USB or USB-C, depending on your ESP32 board)

- **Breadboard and Jumper Wires** (optional but recommended)

- **Optional for Louder Sound:**
  - NPN Transistor (2N2222, BC547, or similar)
  - 1K ohm resistor (brown-black-red bands)
  - External 5V power supply

### Required Software
- Computer (Windows 10/11, macOS 10.12+, or Linux)
- Arduino IDE (we'll install this)
- USB-to-Serial drivers (usually installed automatically)

### Skills Required
- Basic computer skills
- Ability to follow step-by-step instructions
- No programming experience needed (code is provided)

---

## Install Arduino IDE

### Windows Installation

1. **Download Arduino IDE**
   - Go to: https://www.arduino.cc/en/software
   - Click **"Windows Win 10 and newer, 64 bits"** (or "ZIP file" for portable version)
   - Download the installer

2. **Run the Installer**
   - Double-click the downloaded `.exe` file
   - Click "I Agree" to the license
   - Select "Install USB Driver" (important for ESP32)
   - Click "Install"
   - Wait for installation to complete
   - Click "Close"

3. **Launch Arduino IDE**
   - Start Menu → Arduino IDE
   - First launch may take a few seconds

### macOS Installation

1. **Download Arduino IDE**
   - Go to: https://www.arduino.cc/en/software
   - Click **"macOS 10.14 or newer, 64 bits"**
   - Download the `.dmg` file

2. **Install**
   - Open the downloaded `.dmg` file
   - Drag "Arduino" to Applications folder
   - Open Applications → Arduino

3. **Grant Permissions** (if asked)
   - System Preferences → Security & Privacy
   - Click "Open Anyway" for Arduino IDE

### Linux Installation (Ubuntu/Debian)

**Method 1: From Package Manager (Easiest)**
```bash
sudo apt update
sudo apt install arduino
```

**Method 2: From Official Website (Latest Version)**
```bash
# Download from https://www.arduino.cc/en/software
cd ~/Downloads
tar -xvf arduino-*.tar.xz
cd arduino-*/
sudo ./install.sh
```

**Add User to dialout Group** (for serial port access)
```bash
sudo usermod -a -G dialout $USER
# Log out and log back in for changes to take effect
```

---

## Install ESP32 Board Support

This is critical - Arduino IDE needs to know how to program ESP32 boards.

### Step 1: Open Preferences

**Windows/Linux:**
- File → Preferences

**macOS:**
- Arduino IDE → Settings (or Arduino → Preferences)

### Step 2: Add ESP32 Board Manager URL

1. Look for **"Additional Boards Manager URLs"** field
2. Copy and paste this URL:
   ```
   https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json
   ```
3. If there's already a URL there, click the window icon next to the field and add the ESP32 URL on a new line
4. Click **"OK"**

### Step 3: Install ESP32 Board Package

1. **Open Boards Manager**
   - Tools → Board → Boards Manager
   - Or click the boards icon in left sidebar (Arduino IDE 2.0+)

2. **Search and Install**
   - Type **"esp32"** in the search box
   - Find **"esp32 by Espressif Systems"**
   - Click **"Install"** (may take 5-10 minutes)
   - Wait for "Installed" to appear

3. **Verify Installation**
   - Tools → Board → ESP32 Arduino
   - You should see a list of ESP32 boards (ESP32 Dev Module, etc.)

---

## Hardware Requirements

### ESP32 Board Selection

**Recommended Boards:**

| Board | Price | Availability | Notes |
|-------|-------|--------------|-------|
| ESP32-DevKitC V4 | $5-10 | Excellent | Most popular, well-documented |
| ESP32-WROOM-32 | $5-8 | Excellent | Standard module |
| NodeMCU-32S | $8-12 | Good | Arduino form factor |
| ESP32-WROVER | $10-15 | Good | Has extra RAM (not needed for this) |

**⚠️ Important:** Do NOT use:
- ESP32-S2 (has WiFi only, no Bluetooth Classic)
- ESP32-C3 (has BLE only, no Bluetooth Classic)
- ESP32-S3 (varies - check if it has Bluetooth Classic)

**How to identify:** Most ESP32 boards are clearly labeled. If unsure, search the model number online.

### Buzzer Selection

**Type 1: Active Buzzer (Recommended)**
- **Pros:** Simple to use, just apply power, guaranteed sound
- **Cons:** Fixed frequency (usually 2-4 kHz)
- **Voltage:** Get 5V or 3.3V version
- **Price:** $0.50 - $2
- **Identification:** Usually has a sticker on top, 2 pins

**Type 2: Passive Buzzer**
- **Pros:** Can control frequency (requires PWM)
- **Cons:** More complex, requires code modification
- **Voltage:** Usually 3-5V
- **Price:** $0.30 - $1
- **Identification:** Open circuit board visible on bottom

**Type 3: Piezo Buzzer**
- **Pros:** Loudest option
- **Cons:** May need amplifier
- **Price:** $1 - $5

**Recommendation:** Start with a 5V active buzzer for simplest setup.

### Other Components

| Item | Quantity | Notes |
|------|----------|-------|
| Breadboard | 1 | Optional but makes wiring easier |
| Male-to-Male Jumper Wires | 3-5 | For connections |
| USB Cable | 1 | Match your ESP32 port (Micro-USB or USB-C) |
| NPN Transistor (optional) | 1 | 2N2222 or BC547 for louder buzzer |
| 1K Resistor (optional) | 1 | Brown-Black-Red for transistor circuit |

---

## Wiring the Circuit

### Option 1: Direct Connection (Simplest)

**Best for:** Active buzzer that draws less than 40mA

```
ESP32 Pin          Wire               Buzzer
─────────          ────               ──────
GPIO 23  ──────────[Orange]──────────► (+) Positive
GND      ──────────[Black]────────────► (-) Negative
```

**Visual Diagram:**
```
    ┌─────────────────┐
    │     ESP32       │
    │    DevKitC      │
    │                 │
    │  [GPIO 23] ○────┼──► Buzzer (+) [Red Wire]
    │                 │
    │  [GND]     ○────┼──► Buzzer (-) [Black Wire]
    │                 │
    └─────────────────┘
```

**Steps:**
1. Place ESP32 on breadboard (optional)
2. Connect GPIO 23 to buzzer positive (+) - usually red or longer pin
3. Connect GND to buzzer negative (-) - usually black or shorter pin
4. That's it!

### Option 2: Transistor Driver Circuit (For Louder Buzzer)

**Best for:** High-current buzzers or maximum volume

```
                           5V Power
                              │
                              │
                         ┌────┴────┐
                         │ Buzzer  │
                         │ (5V)    │
                         └────┬────┘
                              │ (-)
                              │
              Collector (C) ──┴── NPN Transistor
                              │
ESP32                         │
GPIO 23 ───[1K Resistor]───Base (B)
                              │
                         Emitter (E)
                              │
ESP32 GND ────────────────────┴────
```

**Component Connections:**

1. **ESP32 GPIO 23** → **1K Resistor** → **Transistor Base**
2. **Transistor Collector** → **Buzzer Negative (-)**
3. **Buzzer Positive (+)** → **5V Power** (from ESP32 VIN or external)
4. **Transistor Emitter** → **GND**
5. **ESP32 GND** → **Common GND**

**Breadboard Layout:**
```
Row 1:  5V ───────────────────► Buzzer (+)
Row 2:  Buzzer (-) ───────────► Transistor Collector
Row 3:  Transistor Base ──1K──► GPIO 23
Row 4:  Transistor Emitter ───► GND
Row 5:  ESP32 GND ────────────► GND
```

**Transistor Pin Identification (2N2222):**
- Looking at flat side with legs pointing down:
- Left = Emitter (E)
- Middle = Base (B)
- Right = Collector (C)

### Pin Reference Table

| ESP32 Pin | Function | Connect To |
|-----------|----------|------------|
| GPIO 23 | Buzzer Control | Buzzer (+) or Transistor Base |
| GND | Ground | Buzzer (-) or Emitter |
| VIN or 5V | Power (optional) | Buzzer (+) via transistor |
| 3V3 | 3.3V Power | Not used (unless 3.3V buzzer) |

**Why GPIO 23?**
- Available on all ESP32 boards
- Not used by boot process
- Can source up to 40mA
- Easy to remember
- Can be changed in code if needed

---

## Upload the Code

### Step 1: Open the Arduino Sketch

1. **Navigate to the file**
   - Open File Explorer (Windows) or Finder (macOS)
   - Go to: `reftoolkit2/esp32_buzzer_code/`
   - Double-click **`esp32_buzzer_code.ino`**
   - Arduino IDE should open automatically

2. **Verify the code loaded**
   - You should see code starting with comments
   - File tab should show "esp32_buzzer_code"

### Step 2: Select Your ESP32 Board

1. **Connect ESP32 to Computer**
   - Plug USB cable into ESP32
   - Plug other end into computer
   - ESP32 power LED should light up

2. **Select Board Type**
   - **Tools → Board → esp32 → ESP32 Dev Module**
   - If you have a different board:
     - ESP32-WROOM-32 → Choose "ESP32 Dev Module"
     - NodeMCU-32S → Choose "NodeMCU-32S"
     - ESP32-DevKitC → Choose "ESP32 Dev Module"

3. **Select Port**
   - **Tools → Port**
   - **Windows:** Select `COM3`, `COM4`, or similar
   - **macOS:** Select `/dev/cu.usbserial-*` or `/dev/cu.SLAB_USBtoUART`
   - **Linux:** Select `/dev/ttyUSB0` or `/dev/ttyUSB1`
   
   **Can't see a port?** See troubleshooting section below.

### Step 3: Configure Upload Settings (Important)

Set these in the **Tools** menu:

| Setting | Value | Notes |
|---------|-------|-------|
| **Upload Speed** | 115200 | Start with this; can try 921600 if 115200 works |
| **CPU Frequency** | 240 MHz | Maximum performance |
| **Flash Frequency** | 80 MHz | Standard |
| **Flash Mode** | QIO | Fastest |
| **Flash Size** | 4MB | Check your board specs |
| **Partition Scheme** | Default | Or "Minimal SPIFFS" |
| **Core Debug Level** | None | Or "Info" for debugging |
| **PSRAM** | Disabled | Not needed |

### Step 4: Compile and Upload

1. **Click the Upload button** (→ arrow icon)
   - Or: Sketch → Upload
   - Or: Press `Ctrl+U` (Windows/Linux) or `Cmd+U` (macOS)

2. **Watch the Output Console**
   - Should see "Compiling sketch..."
   - Then "Connecting......"
   - Then upload progress

3. **Wait for "Done uploading"**
   - Takes 30-60 seconds first time
   - Faster on subsequent uploads

**If upload fails**, see troubleshooting section.

### Step 5: Open Serial Monitor

1. **Click Serial Monitor icon** (magnifying glass)
   - Or: Tools → Serial Monitor
   - Or: Press `Ctrl+Shift+M` / `Cmd+Shift+M`

2. **Set baud rate to 115200** (bottom-right dropdown)

3. **You should see:**
   ```
   ESP32 Buzzer Controller Starting...
   Bluetooth device name: RefereeWhistle
   Waiting for connection...
   Pair with this device from Android Bluetooth settings
   ```

4. **If you see garbled text:**
   - Check baud rate is set to 115200
   - Press the EN (reset) button on ESP32

---

## Pairing with Android

### Step 1: Make Sure ESP32 is Running

- Serial Monitor shows "Waiting for connection..."
- ESP32 power LED is on
- No error messages

### Step 2: Pair the Device

1. **On Android Device:**
   - Open **Settings**
   - Tap **Bluetooth** (or Connected devices → Connection preferences → Bluetooth)
   - Make sure Bluetooth is **ON**

2. **Search for Devices:**
   - Tap **"Pair new device"** or **"Available devices"**
   - Wait for scanning to complete
   - Look for **"RefereeWhistle"** in the list

3. **Pair:**
   - Tap **"RefereeWhistle"**
   - If asked for a PIN, enter: **1234**
   - Most devices pair without asking for PIN
   - Wait for "Paired" status

4. **Verify in Serial Monitor:**
   - ESP32 Serial Monitor should show: "Bluetooth device connected"
   - Android should show "RefereeWhistle" under "Paired devices"

### Step 3: Keep Device Paired

- You only need to pair once
- ESP32 will remember the pairing
- Next time, Flutter app will auto-connect

---

## Testing

### Test 1: Buzzer Hardware Test

**Before testing Bluetooth, verify the buzzer works:**

1. **Add Test Code** (temporary):
   - In `setup()`, after `SerialBT.begin()`, add:
   ```cpp
   // Test buzzer
   digitalWrite(BUZZER_PIN, HIGH);
   delay(500);
   digitalWrite(BUZZER_PIN, LOW);
   ```

2. **Upload and Listen**
   - Buzzer should beep once on startup
   - If no sound, check wiring

3. **Remove Test Code** after verifying

### Test 2: Serial Bluetooth Terminal

**Test Bluetooth before using Flutter app:**

1. **Install App:**
   - Android Play Store
   - Search: **"Serial Bluetooth Terminal"**
   - Install the app (blue icon)

2. **Connect:**
   - Open Serial Bluetooth Terminal
   - Tap menu (☰) → Devices
   - Select **"RefereeWhistle"**
   - Should show "Connected"

3. **Send Commands:**
   - Type **`1`** and press Send → Buzzer should turn ON
   - Type **`0`** and press Send → Buzzer should turn OFF
   - ESP32 Serial Monitor shows: "Buzzer ON" / "Buzzer OFF"

4. **Test Rapid Commands:**
   - Quickly alternate: `1`, `0`, `1`, `0`
   - Buzzer should respond immediately

### Test 3: Flutter App Integration

1. **Close Serial Monitor** (important - only one connection at a time)

2. **Run Flutter App:**
   ```bash
   flutter run -d <your-android-device>
   ```

3. **Wait for Connection:**
   - App should show "Searching..."
   - Then "Connecting..."
   - Then "Connected" (green indicator)

4. **Test Touch:**
   - Touch screen anywhere
   - Buzzer should activate within 25-60ms
   - Release → Buzzer stops immediately

5. **Test Rapid Taps:**
   - Try quick successive taps (0.2 sec intervals)
   - Each tap should activate buzzer

---

## Troubleshooting

### Port Not Showing in Arduino IDE

**Problem:** Can't see COM port or /dev/tty* in Tools → Port

**Solutions:**

1. **Check USB Cable:**
   - Some cables are power-only (no data)
   - Try a different cable
   - Look for "data cable" or "sync cable" label

2. **Install USB Drivers (Windows):**
   - Most ESP32 boards use CP210x or CH340 chips
   - Download drivers:
     - **CP210x:** https://www.silabs.com/developers/usb-to-uart-bridge-vcp-drivers
     - **CH340:** http://www.wch-ic.com/downloads/CH341SER_ZIP.html
   - Install and restart computer

3. **Try Different USB Port:**
   - Avoid USB hubs
   - Use direct USB port on computer
   - Try USB 2.0 port instead of USB 3.0

4. **Check Device Manager (Windows):**
   - Press `Win+X` → Device Manager
   - Look under "Ports (COM & LPT)"
   - Should see "Silicon Labs CP210x" or "USB-SERIAL CH340"
   - If yellow warning icon, update driver

5. **Linux Permissions:**
   ```bash
   sudo usermod -a -G dialout $USER
   # Log out and back in
   ls -l /dev/ttyUSB*  # Should see your user in permissions
   ```

### Upload Failed / Timed Out

**Problem:** "Failed to connect to ESP32: Timed out waiting for packet header"

**Solutions:**

1. **Hold BOOT Button Method:**
   - Hold down **BOOT** button on ESP32
   - Click **Upload** in Arduino IDE
   - Wait until "Connecting..." appears
   - Release **BOOT** button
   - Upload should proceed

2. **Reset Method:**
   - Hold **BOOT** button
   - Press and release **EN** (reset) button
   - Release **BOOT** button
   - Click **Upload** immediately

3. **Lower Upload Speed:**
   - Tools → Upload Speed → **115200**
   - Try uploading again

4. **Check Port Selection:**
   - Make sure correct port is selected
   - Port might change after reset - recheck Tools → Port

### Compilation Errors

**Problem:** Code won't compile

**Error: "BluetoothSerial.h: No such file or directory"**
- ESP32 board support not installed
- Go back to "Install ESP32 Board Support" section
- Make sure "esp32 by Espressif Systems" is installed

**Error: "Board ... is unknown"**
- Wrong board selected
- Select Tools → Board → esp32 → ESP32 Dev Module

**Error: Multiple library versions**
- Tools → Manage Libraries
- Search for conflicting library
- Keep only latest version

### Buzzer Not Working

**Problem:** ESP32 uploads successfully but buzzer doesn't activate

**Solutions:**

1. **Check Wiring:**
   - GPIO 23 → Buzzer positive (+)
   - GND → Buzzer negative (-)
   - Buzzer polarity matters for active buzzers!

2. **Test Buzzer Directly:**
   - Disconnect from ESP32
   - Touch buzzer (+) to 3.3V pin
   - Touch buzzer (-) to GND
   - Should make sound - if not, buzzer is bad

3. **Check GPIO 23:**
   - Add to `loop()`:
     ```cpp
     digitalWrite(BUZZER_PIN, HIGH);
     delay(1000);
     digitalWrite(BUZZER_PIN, LOW);
     delay(1000);
     ```
   - Upload and watch buzzer - should toggle every second

4. **Use Multimeter:**
   - Set to voltage measurement
   - Measure GPIO 23 to GND
   - Send command `1` via Bluetooth
   - Should read 3.3V
   - Send command `0`
   - Should read 0V

5. **Try Different GPIO:**
   - Change `BUZZER_PIN` to `GPIO_NUM_22` or `GPIO_NUM_21`
   - Re-upload
   - Update wiring

### Bluetooth Pairing Issues

**Problem:** Can't see "RefereeWhistle" in Bluetooth devices

**Solutions:**

1. **Check Serial Monitor:**
   - Should show "Bluetooth device name: RefereeWhistle"
   - If not, ESP32 didn't boot correctly - press EN button

2. **Reset Bluetooth:**
   - Android: Settings → Apps → Bluetooth → Storage → Clear Cache
   - Turn Bluetooth off and on

3. **Check Board:**
   - NOT ESP32-S2 or ESP32-C3 (no Bluetooth Classic support)
   - Must be regular ESP32

4. **Forget and Re-pair:**
   - Android Bluetooth settings
   - Tap gear icon next to "RefereeWhistle"
   - Tap "Forget"
   - Scan and pair again

**Problem:** Paired but can't connect

1. **Close Serial Monitor:**
   - Serial Monitor uses same connection as Bluetooth
   - Can't have both open simultaneously

2. **Restart ESP32:**
   - Press EN button
   - Or unplug and replug USB

3. **Restart Android Bluetooth:**
   - Turn off Bluetooth
   - Wait 5 seconds
   - Turn on Bluetooth

### High Latency / Slow Response

**Problem:** Buzzer activates but with noticeable delay (> 100ms)

**Solutions:**

1. **Check Distance:**
   - Keep phone within 3 meters of ESP32
   - Remove obstacles between phone and ESP32

2. **Disable Logging:**
   - In code, comment out or remove `Serial.println()` statements in `loop()`
   - Logging adds latency

3. **Check Phone:**
   - Close other apps
   - Disable battery saver mode
   - Make sure phone isn't throttling

4. **Interference:**
   - Move away from WiFi routers
   - Turn off other Bluetooth devices
   - Microwave ovens can interfere (seriously!)

### Serial Monitor Shows Garbled Text

**Problem:** Weird characters instead of readable text

**Solutions:**

1. **Check Baud Rate:**
   - Bottom-right of Serial Monitor
   - Must be **115200**
   - If different, change it

2. **Press EN Button:**
   - Resets ESP32
   - Output should restart clearly

3. **Close and Reopen Serial Monitor:**
   - Tools → Serial Monitor (close)
   - Tools → Serial Monitor (open again)

---

## Advanced Configuration

### Change Bluetooth Device Name

In `esp32_buzzer_code.ino`, find:
```cpp
const char* DEVICE_NAME = "RefereeWhistle";
```

Change to:
```cpp
const char* DEVICE_NAME = "MyWhistle";  // Your custom name
```

**Important:** Also update Flutter app in `lib/main.dart`:
```dart
static const String _esp32DeviceName = 'MyWhistle';
```

### Change GPIO Pin

In code, find:
```cpp
const int BUZZER_PIN = 23;
```

Change to any available GPIO (2, 4, 5, 12-15, 18-19, 21-23, 25-27, 32-33):
```cpp
const int BUZZER_PIN = 22;  // Your chosen GPIO
```

Update wiring accordingly.

### Change PIN Code

In code, find:
```cpp
esp_bt_pin_code_t pin_code = {'1', '2', '3', '4'};
```

Change to your 4-digit PIN:
```cpp
esp_bt_pin_code_t pin_code = {'9', '9', '9', '9'};  // PIN: 9999
```

### Add PWM for Passive Buzzer

For tone generation with passive buzzer:

```cpp
// At top of file
const int BUZZER_FREQUENCY = 3000;  // 3kHz whistle tone
const int BUZZER_CHANNEL = 0;

// In setup(), replace pinMode():
ledcSetup(BUZZER_CHANNEL, BUZZER_FREQUENCY, 8);
ledcAttachPin(BUZZER_PIN, BUZZER_CHANNEL);

// Replace digitalWrite(BUZZER_PIN, HIGH) with:
ledcWrite(BUZZER_CHANNEL, 128);  // 50% duty cycle = ON

// Replace digitalWrite(BUZZER_PIN, LOW) with:
ledcWrite(BUZZER_CHANNEL, 0);  // OFF
```

### Multiple Buzzer Patterns

Add different beep patterns:

```cpp
void shortBeep() {
  digitalWrite(BUZZER_PIN, HIGH);
  delay(100);
  digitalWrite(BUZZER_PIN, LOW);
}

void longBeep() {
  digitalWrite(BUZZER_PIN, HIGH);
  delay(500);
  digitalWrite(BUZZER_PIN, LOW);
}

void tripleBeep() {
  for (int i = 0; i < 3; i++) {
    digitalWrite(BUZZER_PIN, HIGH);
    delay(100);
    digitalWrite(BUZZER_PIN, LOW);
    delay(100);
  }
}
```

Modify Flutter app protocol to use:
- `0x02` = Short beep
- `0x03` = Long beep
- `0x04` = Triple beep

---

## Performance Tips

### Minimize Latency

1. **Remove Debug Prints:**
   - Comment out `Serial.println()` in production
   - Logging adds 5-10ms per message

2. **Use Direct Register Access** (advanced):
   ```cpp
   // Instead of digitalWrite()
   GPIO.out_w1ts = (1 << BUZZER_PIN);  // Set HIGH
   GPIO.out_w1tc = (1 << BUZZER_PIN);  // Set LOW
   ```

3. **Increase CPU Frequency:**
   - Tools → CPU Frequency → 240 MHz

4. **Disable WiFi** (saves power and potential interference):
   ```cpp
   // In setup(), before Bluetooth:
   WiFi.mode(WIFI_OFF);
   ```

### Battery Operation

For battery-powered ESP32:

```cpp
// In setup():
setCpuFrequencyMhz(80);  // Lower CPU speed = less power

// Add sleep mode when idle:
esp_sleep_enable_timer_wakeup(5000000);  // Wake every 5 sec
esp_light_sleep_start();
```

---

## Useful Resources

- **Arduino ESP32 Documentation:** https://docs.espressif.com/projects/arduino-esp32/
- **ESP32 Pinout Reference:** https://randomnerdtutorials.com/esp32-pinout-reference-gpios/
- **Bluetooth Serial Library:** https://github.com/espressif/arduino-esp32/tree/master/libraries/BluetoothSerial
- **ESP32 Datasheet:** https://www.espressif.com/sites/default/files/documentation/esp32_datasheet_en.pdf

---

## Quick Command Reference

### Arduino IDE Shortcuts

| Action | Windows/Linux | macOS |
|--------|---------------|-------|
| Upload | Ctrl+U | Cmd+U |
| Verify/Compile | Ctrl+R | Cmd+R |
| Serial Monitor | Ctrl+Shift+M | Cmd+Shift+M |
| Save | Ctrl+S | Cmd+S |
| Find | Ctrl+F | Cmd+F |

### Serial Monitor Commands

While connected via Serial Bluetooth Terminal:
- Type `1` → Buzzer ON
- Type `0` → Buzzer OFF

---

## Next Steps

1. ✅ Install Arduino IDE
2. ✅ Add ESP32 board support
3. ✅ Wire buzzer to GPIO 23
4. ✅ Upload esp32_buzzer_code.ino
5. ✅ Pair with Android device
6. ✅ Test with Serial Bluetooth Terminal
7. ✅ Run Flutter app
8. ✅ Enjoy <60ms latency!

---

## Summary

**What we accomplished:**
- Installed Arduino IDE with ESP32 support
- Wired buzzer to ESP32 GPIO 23
- Uploaded Bluetooth buzzer controller code
- Paired ESP32 with Android device
- Tested Bluetooth communication
- Integrated with Flutter app

**Result:**
- Touch screen → Buzzer activates in 25-60ms
- Much faster than software audio (100-300ms)
- Louder and more reliable than phone speaker
- Works for rapid successive presses

**Troubleshooting checklist:**
- ✓ Correct board selected (ESP32 Dev Module)
- ✓ Correct port selected (COMx or /dev/tty*)
- ✓ USB cable supports data transfer
- ✓ Buzzer wired correctly (polarity matters!)
- ✓ Bluetooth paired on Android
- ✓ Serial Monitor closed when using Flutter app
- ✓ ESP32 is regular ESP32 (not S2 or C3)

---

## Support

If you encounter issues not covered in the troubleshooting section:

1. Check ESP32 Serial Monitor for error messages
2. Verify hardware connections with multimeter
3. Test buzzer independently (connect to 3.3V directly)
4. Try the test code in the Testing section
5. Check ESP32 is within Bluetooth range (< 10m)

Most issues are:
- Wrong USB cable (power-only)
- Incorrect buzzer polarity
- Wrong ESP32 board variant
- Serial Monitor open while Flutter app trying to connect
