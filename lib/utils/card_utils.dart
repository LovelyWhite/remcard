import 'dart:collection';

class CardUtils {
  /// 解析扑克牌字符串，返回每种牌的数量
  ///
  /// [cardString] 输入的扑克牌字符串，可能包含 W,w,2,A,K,Q,J,10,9,8,7,6,5,4,3
  /// 返回一个 Map，key 为牌面，value 为该牌面的数量
  static Map<String, int> parseCardString(String cardString) {
    if (cardString.isEmpty) {
      return {};
    }

    final Map<String, int> cardCount = SplayTreeMap<String, int>();
    int i = 0;

    while (i < cardString.length) {
      String card;
      // 处理 "10" 这种两位数的特殊情况
      if (i < cardString.length - 1 && cardString.substring(i, i + 2) == "10") {
        card = "10";
        i += 2;
      } else {
        if (cardString[i] == 'W') {
          card = '大';
        } else if (cardString[i] == 'w') {
          card = '小';
        } else {
          card = cardString[i];
        }
        i += 1;
      }

      // 统计牌面数量
      cardCount[card] = (cardCount[card] ?? 0) + 1;
    }

    // 过滤掉数量为 0 的牌
    return Map.fromEntries(cardCount.entries.where((entry) => entry.value > 0));
  }
}
