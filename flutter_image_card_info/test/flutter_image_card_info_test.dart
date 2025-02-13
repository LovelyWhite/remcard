import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_image_card_info/flutter_image_card_info.dart';
import 'package:flutter_image_card_info/flutter_image_card_info_platform_interface.dart';
import 'package:flutter_image_card_info/flutter_image_card_info_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFlutterImageCardInfoPlatform
    with MockPlatformInterfaceMixin
    implements FlutterImageCardInfoPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
  
  @override
  Future<String?> recognizeImage(String imagePath) {
    return Future.value('test');
  }
}

void main() {
  final FlutterImageCardInfoPlatform initialPlatform = FlutterImageCardInfoPlatform.instance;

  test('$MethodChannelFlutterImageCardInfo is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFlutterImageCardInfo>());
  });

  test('getPlatformVersion', () async {
    FlutterImageCardInfo flutterImageCardInfoPlugin = FlutterImageCardInfo();
    MockFlutterImageCardInfoPlatform fakePlatform = MockFlutterImageCardInfoPlatform();
    FlutterImageCardInfoPlatform.instance = fakePlatform;

    expect(await flutterImageCardInfoPlugin.getPlatformVersion(), '42');
  });
}
