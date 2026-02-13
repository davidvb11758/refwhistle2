import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const WhistleApp());
}

// Global timer state to persist across screen changes
class TimerState {
  static final TimerState _instance = TimerState._internal();
  factory TimerState() => _instance;
  TimerState._internal();

  Timer? _timer;
  int _remainingSeconds = 30;
  bool _isRunning = false;
  int _selectedPreset = 30;
  final List<Function()> _listeners = [];

  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  int get selectedPreset => _selectedPreset;

  void addListener(Function() listener) {
    _listeners.add(listener);
  }

  void removeListener(Function() listener) {
    _listeners.remove(listener);
  }

  void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  void selectPreset(int seconds) {
    _selectedPreset = seconds;
    _remainingSeconds = seconds;
    stop();
    _notifyListeners();
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        _notifyListeners();
      } else {
        stop();
      }
    });
    _notifyListeners();
  }

  void stop() {
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
    _notifyListeners();
  }

  void reset() {
    stop();
    _remainingSeconds = _selectedPreset;
    _notifyListeners();
  }

  void dispose() {
    _timer?.cancel();
    _listeners.clear();
  }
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
  
  // Score keeping
  int _teamAScore = 0;
  int _teamBScore = 0;
  bool _isSwapped = false; // Track if teams are swapped
  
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

  void _incrementScore(bool isTeamA) {
    setState(() {
      if (isTeamA) {
        _teamAScore = (_teamAScore + 1) % 100; // Loop from 99 to 0
      } else {
        _teamBScore = (_teamBScore + 1) % 100;
      }
    });
  }

  void _decrementScore(bool isTeamA) {
    setState(() {
      if (isTeamA) {
        _teamAScore = (_teamAScore - 1 + 100) % 100; // Loop from 0 to 99
      } else {
        _teamBScore = (_teamBScore - 1 + 100) % 100;
      }
    });
  }

  void _swapTeams() {
    setState(() {
      _isSwapped = !_isSwapped;
    });
  }

  Widget _buildScoreDisplay({
    required int score,
    required Color backgroundColor,
    required bool isTeamA,
    required bool isLeftSide,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;
    final scoreHeight = screenHeight * 0.30; // 20% larger (was 0.25)
    final scoreWidth = scoreHeight * 0.8; // Adjust width based on height

    return Positioned(
      top: 0, // Move to top of screen
      left: isLeftSide ? 0 : null,
      right: isLeftSide ? null : 0,
      child: GestureDetector(
        onVerticalDragEnd: (details) {
          // Swipe up: negative velocity
          if (details.primaryVelocity != null) {
            if (details.primaryVelocity! < -100) {
              _incrementScore(isTeamA);
            } else if (details.primaryVelocity! > 100) {
              _decrementScore(isTeamA);
            }
          }
        },
        child: Container(
          width: scoreWidth,
          height: scoreHeight,
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(
              color: Colors.white,
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              score.toString().padLeft(2, '0'),
              style: const TextStyle(
                fontSize: 90, // 25% larger (was 72)
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFeatures: [
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _connection?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final scoreHeight = screenHeight * 0.30; // 20% larger
    final swapIconSize = 40.0;
    final swapIconPadding = swapIconSize * 0.20; // 20% of icon width
    final timerIconSize = 90.0; // 50% larger (was 60)
    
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
            // Team A Score Display (left or right based on swap)
            _buildScoreDisplay(
              score: _teamAScore,
              backgroundColor: Colors.red.shade700,
              isTeamA: true,
              isLeftSide: !_isSwapped,
            ),
            // Team B Score Display (right or left based on swap)
            _buildScoreDisplay(
              score: _teamBScore,
              backgroundColor: Colors.blue.shade700,
              isTeamA: false,
              isLeftSide: _isSwapped,
            ),
            // Swap teams icon at top center with transparent padding
            Positioned(
              top: 8, // Near the top
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  // Add transparent padding around the icon
                  padding: EdgeInsets.all(swapIconPadding),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _swapTeams,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: swapIconSize,
                        height: swapIconSize,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.6),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.swap_horiz,
                          color: Colors.white.withOpacity(0.9),
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Connection status indicator (below scores)
            Positioned(
              top: scoreHeight + 8,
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
            // Timer button in lower left
            Positioned(
              bottom: 16,
              left: 16,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TimerScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(45),
                  child: Container(
                    width: timerIconSize,
                    height: timerIconSize,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(45),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.timer,
                      color: Colors.white.withOpacity(0.9),
                      size: 48, // Larger icon size for larger button
                    ),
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

// Timer Screen
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final TimerState _timerState = TimerState();
  final List<int> _presets = [30, 60, 120, 180, 600]; // in seconds

  @override
  void initState() {
    super.initState();
    _timerState.addListener(_onTimerUpdate);
  }

  @override
  void dispose() {
    _timerState.removeListener(_onTimerUpdate);
    super.dispose();
  }

  void _onTimerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString()}:${secs.toString().padLeft(2, '0')}';
  }

  String _getPresetLabel(int seconds) {
    if (seconds < 60) {
      return '0:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${seconds ~/ 60}:00';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Row(
              children: [
                // Left side - Time presets (30% of screen)
                Container(
                  width: MediaQuery.of(context).size.width * 0.3,
                  color: Colors.grey.shade900,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _presets.map((preset) {
                      final isSelected = _timerState.selectedPreset == preset;
                      return GestureDetector(
                        onTap: () {
                          _timerState.selectPreset(preset);
                          _timerState.start();
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.blue.withOpacity(0.5)
                                : Colors.transparent,
                            border: Border(
                              bottom: BorderSide(
                                color: Colors.grey.shade800,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Text(
                            _getPresetLabel(preset),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade400,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                // Right side - Timer display and controls (70% of screen)
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.blue.shade800,
                          Colors.blue.shade900,
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Large countdown display
                        Text(
                          _formatTime(_timerState.remainingSeconds),
                          style: TextStyle(
                            fontSize: 120,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.95),
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 60),
                        // Start/Stop and Reset buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Start/Stop button
                            ElevatedButton(
                              onPressed: () {
                                if (_timerState.isRunning) {
                                  _timerState.stop();
                                } else {
                                  _timerState.start();
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _timerState.isRunning
                                    ? Colors.red.shade700
                                    : Colors.green.shade700,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 48,
                                  vertical: 24,
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                _timerState.isRunning ? 'STOP' : 'START',
                              ),
                            ),
                            const SizedBox(width: 20),
                            // Reset button
                            ElevatedButton(
                              onPressed: () {
                                _timerState.reset();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade700,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 40,
                                  vertical: 24,
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('RESET'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Back button in lower left
            Positioned(
              bottom: 16,
              left: 16,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.sports,
                      color: Colors.white.withOpacity(0.9),
                      size: 32,
                    ),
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
