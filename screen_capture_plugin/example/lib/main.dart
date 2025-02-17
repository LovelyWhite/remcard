import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:screen_capture_plugin/screen_capture_plugin.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Uint8List? _lastCapturedImage;
  bool _isCapturing = false;

  Future<void> _toggleScreenCapture() async {
    if (!_isCapturing) {
      await ScreenCapturePlugin.startScreenCapture(
        interval: 1.0, // Capture every second
        onCapture: (imageData) {
          setState(() {
            _lastCapturedImage = imageData;
          });
        },
      );
    } else {
      await ScreenCapturePlugin.stopScreenCapture();
    }
    setState(() {
      _isCapturing = !_isCapturing;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen Capture Example'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_lastCapturedImage != null)
              Expanded(
                child: Image.memory(
                  _lastCapturedImage!,
                  fit: BoxFit.contain,
                ),
              )
            else
              const Text('No captured image yet'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _toggleScreenCapture,
              child: Text(_isCapturing ? 'Stop Capture' : 'Start Capture'),
            ),
          ],
        ),
      ),
    );
  }
}
