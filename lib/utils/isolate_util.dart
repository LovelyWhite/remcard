import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:rem_card/utils/card_utils.dart';

class IsolateUtil {
  static const String channelName = 'card_update_channel';

  /// 发送卡牌更新消息到悬浮窗
  static Future<void> sendCardUpdate(String cardString) async {
    try {
      final cardCounts = CardUtils.parseCardString(cardString);
      await FlutterOverlayWindow.shareData({
        'type': 'card_update',
        'data': cardCounts,
      });
    } catch (e) {
      print('发送卡牌更新消息失败: $e');
    }
  }

  // 减去卡牌数量
  static Future<void> subtractCardUpdate(
      String cardString, String cardType) async {
    try {
      final cardCounts = CardUtils.parseCardString(cardString);
      print("$cardType: $cardCounts");
      await FlutterOverlayWindow.shareData({
        'type': 'subtract_card',
        'data': cardCounts,
        'cardType': cardType,
      });
    } catch (e) {
      print('发送减去卡牌数量消息失败: $e');
    }
  }

  static Future<void> initCardCount() async {
    await FlutterOverlayWindow.shareData({
      'type': 'init_card_count',
    });
  }
}
