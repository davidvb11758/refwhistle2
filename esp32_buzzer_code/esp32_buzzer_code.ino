/*
 * ESP32 Bluetooth Buzzer Controller
 * 
 * This Arduino sketch enables ESP32 to receive Bluetooth commands from
 * the Flutter whistle app and control a buzzer with minimal latency.
 * 
 * HARDWARE SETUP:
 * - ESP32 Development Board
 * - Active buzzer (or passive buzzer with transistor driver)
 * - Buzzer connected to GPIO 23
 * - Optional: Transistor (NPN like 2N2222) if buzzer current > 40mA
 * 
 * CIRCUIT (with transistor driver for higher current):
 * 
 *   GPIO 23 ---[1K resistor]--- Base (NPN transistor)
 *                               Collector --- Buzzer (+)
 *                               Emitter ----- GND
 *   VCC (5V) -------------------- Buzzer (-)
 * 
 * CIRCUIT (direct connection for low-current buzzer):
 * 
 *   GPIO 23 --- Buzzer (+)
 *   GND --------- Buzzer (-)
 * 
 * PROTOCOL:
 * - 0x01 = Buzzer ON (GPIO HIGH)
 * - 0x00 = Buzzer OFF (GPIO LOW)
 * 
 * PAIRING:
 * 1. Upload this sketch to ESP32
 * 2. Open Serial Monitor to see "Bluetooth ready"
 * 3. On Android: Settings → Bluetooth → Pair with "RefereeWhistle"
 * 4. Default PIN is "1234" (or pair without PIN)
 * 5. Launch Flutter app - it will auto-connect
 * 
 * LATENCY OPTIMIZATION:
 * - No delays in loop()
 * - Direct GPIO write (no debouncing)
 * - Single byte command (no parsing overhead)
 * - Bluetooth Classic SPP (faster than BLE)
 * 
 * Expected total latency: 25-60ms from Flutter tap to buzzer activation
 */

#include "BluetoothSerial.h"

// Check if Bluetooth is available
#if !defined(CONFIG_BT_ENABLED) || !defined(CONFIG_BLUEDROID_ENABLED)
#error Bluetooth is not enabled! Please run `make menuconfig` to enable it
#endif

// Bluetooth Serial object
BluetoothSerial SerialBT;

// GPIO pin for buzzer control
const int BUZZER_PIN = 23;

// Bluetooth device name (must match Flutter app)
const char* DEVICE_NAME = "RefereeWhistle";

void setup() {
  // Initialize Serial for debugging
  Serial.begin(115200);
  Serial.println("ESP32 Buzzer Controller Starting...");
  
  // Configure buzzer pin as output
  pinMode(BUZZER_PIN, OUTPUT);
  digitalWrite(BUZZER_PIN, LOW);  // Start with buzzer off
  
  // Initialize Bluetooth with device name
  if (!SerialBT.begin(DEVICE_NAME)) {
    Serial.println("Bluetooth initialization failed!");
    while(1);  // Halt if Bluetooth fails
  }
  
  Serial.print("Bluetooth device name: ");
  Serial.println(DEVICE_NAME);
  Serial.println("Waiting for connection...");
  Serial.println("Pair with this device from Android Bluetooth settings");
}

void loop() {
  // Check if data is available from Bluetooth
  if (SerialBT.available()) {
    // Read single byte command
    uint8_t command = SerialBT.read();
    
    // Direct GPIO control based on command
    // 0x01 = ON, 0x00 = OFF, any other value = OFF (safety)
    if (command == 0x01) {
      digitalWrite(BUZZER_PIN, HIGH);  // Buzzer ON
      Serial.println("Buzzer ON");
    } else {
      digitalWrite(BUZZER_PIN, LOW);   // Buzzer OFF
      if (command == 0x00) {
        Serial.println("Buzzer OFF");
      } else {
        Serial.print("Unknown command: 0x");
        Serial.println(command, HEX);
        Serial.println("Buzzer OFF (safety)");
      }
    }
  }
  
  // No delays - minimal latency loop
}

/*
 * TROUBLESHOOTING:
 * 
 * 1. "Bluetooth initialization failed!"
 *    - Check that Bluetooth is enabled in ESP32 board settings
 *    - Try different ESP32 board
 * 
 * 2. Can't pair with device
 *    - Make sure Bluetooth is enabled on Android
 *    - Try restarting ESP32
 *    - Check Serial Monitor for "Bluetooth device name" message
 * 
 * 3. Connected but no buzzer sound
 *    - Check buzzer polarity
 *    - Verify GPIO 23 connection
 *    - Test buzzer with: digitalWrite(BUZZER_PIN, HIGH);
 *    - Check Serial Monitor for "Buzzer ON/OFF" messages
 * 
 * 4. Buzzer too quiet
 *    - Use transistor driver circuit for more current
 *    - Try different buzzer (active buzzer recommended)
 *    - Use external 5V supply for buzzer (not ESP32 pin)
 * 
 * 5. High latency
 *    - Check for delays in loop()
 *    - Ensure using Bluetooth Classic (not BLE)
 *    - Keep ESP32 close to phone (< 3 meters)
 * 
 * TESTING:
 * 
 * To test without Flutter app, send commands via Serial Bluetooth Terminal:
 * - Send '1' or 0x01 → Buzzer should turn ON
 * - Send '0' or 0x00 → Buzzer should turn OFF
 * 
 * ADVANCED MODIFICATIONS:
 * 
 * For PWM tone generation (passive buzzer):
 * 
 *   const int FREQUENCY = 3000;  // 3kHz whistle frequency
 *   
 *   if (command == 0x01) {
 *     ledcSetup(0, FREQUENCY, 8);
 *     ledcAttachPin(BUZZER_PIN, 0);
 *     ledcWrite(0, 128);  // 50% duty cycle
 *   } else {
 *     ledcWrite(0, 0);    // Stop PWM
 *   }
 * 
 * For variable duration commands (add to protocol):
 *   0x02 = Short beep (100ms)
 *   0x03 = Long beep (500ms)
 *   0x04 = Triple beep
 */
