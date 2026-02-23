import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:rem_card/utils/card_utils.dart';

class IsolateUtil {
  static const String channelName = 'card_update_channel';

  // 减去卡牌数量
  static Future<void> subtractCard(String cardString, String cardType) async {
    try {
      final cardCounts = CardUtils.parseCardString(cardString);
      print("subtract $cardType: $cardCounts");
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

  // 更新卡牌数量
  static Future<void> updateCard(String cardString, String cardType) async {
    try {
      final cardCounts = CardUtils.parseCardString(cardString);
      print("update $cardType: $cardCounts");
      await FlutterOverlayWindow.shareData({
        'type': 'update_card',
        'data': cardCounts,
        'cardType': cardType,
      });
    } catch (e) {
      print('发送更新卡牌数量消息失败: $e');
    }
  }
}
