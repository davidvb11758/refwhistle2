import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const WhistleApp());
}

class WhistleApp extends StatelessWidget {
  const WhistleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Referee Whistle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const WhistleScreen(),
    );
  }
}

class WhistleScreen extends StatefulWidget {
  const WhistleScreen({super.key});

  @override
  State<WhistleScreen> createState() => _WhistleScreenState();
}

class _WhistleScreenState extends State<WhistleScreen> {
  BluetoothConnection? _connection;
  bool _isPressed = false;
  bool _isConnected = false;
  String _connectionStatus = 'Searching...';
  
  // ESP32 device name to search for
  static const String _esp32DeviceName = 'RefereeWhistle';
  
  // Command bytes for minimal latency
  static final Uint8List _buzzerOn = Uint8List.fromList([0x01]);
  static final Uint8List _buzzerOff = Uint8List.fromList([0x00]);

  @override
  void initState() {
    super.initState();
    _initializeBluetooth();
  }

  Future<void> _initializeBluetooth() async {
    try {
      // Request Bluetooth permissions
      await _requestPermissions();
      
      // Check if Bluetooth is enabled
      bool? isEnabled = await FlutterBluetoothSerial.instance.isEnabled;
      if (isEnabled == false) {
        setState(() {
          _connectionStatus = 'Bluetooth disabled';
        });
        return;
      }
      
      // Auto-connect to paired ESP32 device
      await _autoConnectToESP32();
    } catch (e) {
      debugPrint('Bluetooth initialization error: $e');
      setState(() {
        _connectionStatus = 'Error: $e';
      });
    }
  }

  Future<void> _requestPermissions() async {
    // Request necessary permissions for Bluetooth
    await [
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
    ].request();
  }

  Future<void> _autoConnectToESP32() async {
    try {
      setState(() {
        _connectionStatus = 'Searching for $_esp32DeviceName...';
      });
      
      // Get list of bonded (paired) devices
      List<BluetoothDevice> devices = 
          await FlutterBluetoothSerial.instance.getBondedDevices();
      
      // Find the ESP32 device by name
      BluetoothDevice? esp32Device;
      for (var device in devices) {
        if (device.name == _esp32DeviceName) {
          esp32Device = device;
          break;
        }
      }
      
      if (esp32Device == null) {
        setState(() {
          _connectionStatus = 'ESP32 not paired';
          _isConnected = false;
        });
        return;
      }
      
      setState(() {
        _connectionStatus = 'Connecting...';
      });
      
      // Connect to the ESP32 device
      _connection = await BluetoothConnection.toAddress(esp32Device.address);
      
      setState(() {
        _isConnected = true;
        _connectionStatus = 'Connected';
      });
      
      debugPrint('Connected to $_esp32DeviceName');
      
      // Listen for disconnection
      _connection?.input?.listen(
        (_) {},
        onDone: () {
          setState(() {
            _isConnected = false;
            _connectionStatus = 'Disconnected';
          });
          debugPrint('Disconnected from ESP32');
          // Attempt to reconnect after delay
          Future.delayed(const Duration(seconds: 2), _autoConnectToESP32);
        },
      );
      
    } catch (e) {
      debugPrint('Connection error: $e');
      setState(() {
        _connectionStatus = 'Connection failed';
        _isConnected = false;
      });
      // Retry connection after delay
      Future.delayed(const Duration(seconds: 3), _autoConnectToESP32);
    }
  }

  // Fire-and-forget command sending for minimal latency
  void _activateBuzzer() {
    if (_connection != null && _isConnected) {
      try {
        _connection!.output.add(_buzzerOn);
      } catch (e) {
        debugPrint('Error sending ON command: $e');
      }
    }
  }

  void _deactivateBuzzer() {
    if (_connection != null && _isConnected) {
      try {
        _connection!.output.add(_buzzerOff);
      } catch (e) {
        debugPrint('Error sending OFF command: $e');
      }
    }
  }

  void _handleTouchDown() {
    setState(() {
      _isPressed = true;
    });
    _activateBuzzer();
  }

  void _handleTouchUp() {
    setState(() {
      _isPressed = false;
    });
    _deactivateBuzzer();
  }

  @override
  void dispose() {
    _connection?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Main touch area
            GestureDetector(
              onTapDown: (_) => _handleTouchDown(),
              onTapUp: (_) => _handleTouchUp(),
              onTapCancel: () => _handleTouchUp(),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _isPressed
                        ? [
                            Colors.green.shade700,
                            Colors.green.shade900,
                          ]
                        : [
                            Colors.blue.shade600,
                            Colors.blue.shade900,
                          ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isPressed ? Icons.bluetooth_connected : Icons.bluetooth,
                        size: 120,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        _isPressed ? 'BUZZING!' : 'TAP TO ACTIVATE',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white.withOpacity(0.9),
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _isPressed
                            ? 'Release to stop'
                            : 'Press and hold',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Connection status indicator (minimal UI)
            Positioned(
              top: 16,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _isConnected
                        ? Colors.green.withOpacity(0.8)
                        : Colors.red.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isConnected ? Icons.check_circle : Icons.error,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _connectionStatus,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
