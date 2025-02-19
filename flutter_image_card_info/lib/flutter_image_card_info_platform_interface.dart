import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'dart:typed_data';

import 'flutter_image_card_info_method_channel.dart';

abstract class FlutterImageCardInfoPlatform extends PlatformInterface {
  /// Constructs a FlutterImageCardInfoPlatform.
  FlutterImageCardInfoPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterImageCardInfoPlatform _instance = MethodChannelFlutterImageCardInfo();

  /// The default instance of [FlutterImageCardInfoPlatform] to use.
  ///
  /// Defaults to [MethodChannelFlutterImageCardInfo].
  static FlutterImageCardInfoPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FlutterImageCardInfoPlatform] when
  /// they register themselves.
  static set instance(FlutterImageCardInfoPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  Future<String?> recognizeImage(Uint8List imageData, int recognizerLock) {
    throw UnimplementedError('recognizeImage() has not been implemented.');
  }
}
