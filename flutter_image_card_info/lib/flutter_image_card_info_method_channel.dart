import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';

import 'flutter_image_card_info_platform_interface.dart';

/// An implementation of [FlutterImageCardInfoPlatform] that uses method channels.
class MethodChannelFlutterImageCardInfo extends FlutterImageCardInfoPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('flutter_image_card_info');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<String?> recognizeImage(Uint8List imageData, int recognizerLock) async {
    final result = await methodChannel.invokeMethod<String>(
      'recognizeImage',
      {
        'imageData': imageData,
        'recognizerLock': recognizerLock,
      },
    );
    return result;
  }
}
