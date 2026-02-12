import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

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
  late AudioPlayer _audioPlayer;
  bool _isPressed = false;
  bool _isAudioReady = false;

  @override
  void initState() {
    super.initState();
    _initializeAudio();
  }

  Future<void> _initializeAudio() async {
    _audioPlayer = AudioPlayer();
    
    // Configure for low-latency playback
    await _audioPlayer.setReleaseMode(ReleaseMode.stop);
    
    // Pre-load the audio source for minimal latency
    await _audioPlayer.setSource(AssetSource('sounds/whistle.wav'));
    
    setState(() {
      _isAudioReady = true;
    });
  }

  Future<void> _startSound() async {
    if (!_isAudioReady) return;
    
    try {
      // Stop any existing playback and restart
      await _audioPlayer.stop();
      await _audioPlayer.resume();
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  Future<void> _stopSound() async {
    if (!_isAudioReady) return;
    
    try {
      await _audioPlayer.stop();
    } catch (e) {
      debugPrint('Error stopping sound: $e');
    }
  }

  void _handleTouchDown() {
    setState(() {
      _isPressed = true;
    });
    _startSound();
  }

  void _handleTouchUp() {
    setState(() {
      _isPressed = false;
    });
    _stopSound();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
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
                    _isPressed ? Icons.volume_up : Icons.sports,
                    size: 120,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    _isPressed ? 'BLOWING!' : 'TAP TO WHISTLE',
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
                  if (!_isAudioReady) ...[
                    const SizedBox(height: 40),
                    const CircularProgressIndicator(
                      color: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Loading audio...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
