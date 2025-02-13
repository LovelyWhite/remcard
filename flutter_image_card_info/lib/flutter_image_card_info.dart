export 'flutter_image_card_info_platform_interface.dart';
export 'flutter_image_card_info_method_channel.dart';

import 'flutter_image_card_info_platform_interface.dart';

class FlutterImageCardInfo {
  Future<String?> getPlatformVersion() {
    return FlutterImageCardInfoPlatform.instance.getPlatformVersion();
  }

  Future<String?> recognizeImage(String imagePath) {
    return FlutterImageCardInfoPlatform.instance.recognizeImage(imagePath);
  }
}
