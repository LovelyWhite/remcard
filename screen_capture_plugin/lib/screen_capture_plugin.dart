import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

typedef OnScreenCaptureCallback = void Function(Uint8List imageData);

class ScreenCapturePlugin {
  static const MethodChannel _channel = MethodChannel('screen_capture_plugin');
  static OnScreenCaptureCallback? _captureCallback;

  /// 开始截屏
  /// [interval] 截屏时间间隔（秒）
  /// [onCapture] 截屏回调函数
  /// 返回值：是否成功开启截屏
  static Future<bool> startScreenCapture({
    required double interval,
    required OnScreenCaptureCallback onCapture,
  }) async {
    _captureCallback = onCapture;
    _channel.setMethodCallHandler(_handleMethodCall);
    final bool result = await _channel.invokeMethod('startScreenCapture', {'interval': interval});
    if (!result) {
      _captureCallback = null;
      _channel.setMethodCallHandler(null);
    }
    return result;
  }

  static Future<void> stopScreenCapture() async {
    await _channel.invokeMethod('stopScreenCapture');
    _captureCallback = null;
    _channel.setMethodCallHandler(null);
  }

  static Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onScreenCapture':
        if (_captureCallback != null) {
          final Uint8List imageData = call.arguments;
          _captureCallback!(imageData);
        }
        break;
      default:
        throw PlatformException(
          code: 'Unimplemented',
          details: 'Method ${call.method} not implemented',
        );
    }
  }
}
