# ESP32 Buzzer Code - Files Reference

## Primary Files (Arduino IDE)

| File | Purpose | Usage |
|------|---------|-------|
| `esp32_buzzer_code.ino` | **Arduino sketch - main code** | Open and upload in Arduino IDE |
| `IMPLEMENTATION_GUIDE.md` | **Complete step-by-step guide** | **Start here!** Follow Phase 1-10 |
| `ESP32_SETUP_GUIDE.md` | Detailed setup & troubleshooting | Reference when needed |
| `README.md` | Quick overview | This file |

---

## Alternative Files (ESP-IDF - Advanced Users Only)

These files are for professional development using ESP-IDF instead of Arduino IDE. **Most users should ignore these.**

| File | Purpose | Notes |
|------|---------|-------|
| `main_bluetooth_buzzer.c` | ESP-IDF C source code | Alternative to Arduino .ino |
| `CMakeLists.txt` | ESP-IDF build config | ESP-IDF only |
| `main_CMakeLists.txt` | ESP-IDF component config | ESP-IDF only |
| `PROJECT_STRUCTURE.txt` | ESP-IDF project layout | ESP-IDF only |

**Use ESP-IDF if:** You need professional tooling, production optimization, or are already familiar with ESP-IDF.

---

### Documentation Files

| File | Purpose |
|------|---------|
| `README.md` | Quick start for both Arduino and ESP-IDF |
| `ESP32_SETUP_GUIDE.md` | **Complete ESP-IDF setup guide** (installation, wiring, troubleshooting) |
| `PROJECT_STRUCTURE.txt` | ESP-IDF project structure reference |
| `FILES_REFERENCE.md` | This file - explains all files |

---

## Recommended Approach

**For 99% of users:** Use Arduino IDE with `esp32_buzzer_code.ino`

### Arduino IDE (Recommended)
- ✅ Beginner-friendly
- ✅ Complete guides provided
- ✅ 30-60 minute setup
- ✅ GUI-based IDE
- ✅ Achieves same 25-60ms latency
- ✅ Easier troubleshooting

### ESP-IDF (Advanced Only)
- ⚠️ Steeper learning curve
- ⚠️ Command-line based
- ⚠️ Longer setup time
- ✅ Professional tooling
- ✅ More control
- ✅ Better for production optimization

---

## How to Use This Project

### For Arduino IDE (Recommended - Start Here!)

**Step 1: Read the guides in order:**
1. **IMPLEMENTATION_GUIDE.md** - Follow Phase 1-10 step-by-step
2. **ESP32_SETUP_GUIDE.md** - Reference for detailed setup & troubleshooting
3. **README.md** - Quick overview (this file)

**Step 2: Main file to use:**
- **`esp32_buzzer_code.ino`** - Open in Arduino IDE and upload

**Step 3: Ignore these files** (ESP-IDF only):
- `main_bluetooth_buzzer.c`
- `CMakeLists.txt`
- `main_CMakeLists.txt`
- `PROJECT_STRUCTURE.txt`

---

## Quick Reference

### Arduino IDE Workflow
1. Open `esp32_buzzer_code.ino` in Arduino IDE
2. Select board: Tools → Board → ESP32 Dev Module
3. Select port: Tools → Port → (your COM port)
4. Click Upload button (→)
5. Open Serial Monitor to verify

### Expected Results
- **Upload time**: 30-60 seconds
- **Startup message**: "Bluetooth device name: RefereeWhistle"
- **Pairing**: Visible as "RefereeWhistle" on Android
- **Latency**: 25-60ms from touch to buzzer

---

## Documentation Summary

| Guide | Pages | Best For |
|-------|-------|----------|
| **IMPLEMENTATION_GUIDE.md** | 35 | **Complete walkthrough - start here** |
| **ESP32_SETUP_GUIDE.md** | 30 | Detailed troubleshooting reference |
| **FILES_REFERENCE.md** | 5 | Understanding file structure |
| **README.md** | 3 | Quick overview |

---

## Troubleshooting Quick Links

**Common Issues:**
- Can't find COM port → ESP32_SETUP_GUIDE.md, "Port Not Showing"
- Upload failed → ESP32_SETUP_GUIDE.md, "Upload Failed"
- No buzzer sound → IMPLEMENTATION_GUIDE.md, Phase 5
- Can't pair → ESP32_SETUP_GUIDE.md, "Bluetooth Pairing Issues"
- High latency → ESP32_SETUP_GUIDE.md, "High Latency"

---

## Getting Help

**Look in this order:**
1. **IMPLEMENTATION_GUIDE.md** - Phase-by-phase troubleshooting
2. **ESP32_SETUP_GUIDE.md** - Comprehensive troubleshooting section
3. **Code comments** in `esp32_buzzer_code.ino` - Inline documentation
4. **Serial Monitor output** - Error messages and debug info

**Common solutions:**
- Check USB cable (must support data)
- Verify buzzer polarity (+ and -)
- Confirm ESP32 is NOT S2 or C3 variant
- Close Serial Monitor before connecting Flutter app
- Press BOOT button during upload if stuck
