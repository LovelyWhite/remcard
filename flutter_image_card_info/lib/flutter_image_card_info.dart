export 'flutter_image_card_info_platform_interface.dart';
export 'flutter_image_card_info_method_channel.dart';

import 'flutter_image_card_info_platform_interface.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/services.dart';

class FlutterImageCardInfo {
  static const MethodChannel _channel = MethodChannel('flutter_image_card_info');

  static Future<String?> getPlatformVersion() async {
    final String? version = await _channel.invokeMethod('getPlatformVersion');
    return version;
  }

  /// 初始化识别器
  /// 返回识别器锁
  static Future<int> initRecognizer() async {
    try {
      final int recognizerLock = await _channel.invokeMethod('initRecognizer');
      return recognizerLock;
    } on PlatformException catch (e) {
      print('Failed to initialize recognizer: ${e.message}');
      return 0;
    }
  }

  /// 释放识别器
  /// [recognizerLock] 识别器锁
  static Future<void> releaseRecognizer(int recognizerLock) async {
    try {
      await _channel.invokeMethod('releaseRecognizer', {
        'recognizerLock': recognizerLock,
      });
    } on PlatformException catch (e) {
      print('Failed to release recognizer: ${e.message}');
    }
  }

  /// 识别图像
  /// [imageData] 图像数据（JPEG格式的Uint8List）
  /// [recognizerLock] 识别器锁
  /// 返回识别结果字符串
  static Future<String?> recognizeImage(Uint8List imageData, int recognizerLock) async {
    try {
      final String? result = await _channel.invokeMethod('recognizeImage', {
        'imageData': imageData,
        'recognizerLock': recognizerLock,
      });
      return result;
    } on PlatformException catch (e) {
      print('Failed to recognize image: ${e.message}');
      return null;
    }
  }
}
