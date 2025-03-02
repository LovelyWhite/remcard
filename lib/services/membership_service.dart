import 'package:rem_card/utils/http_util.dart';
import 'package:rem_card/models/membership.dart';
import 'package:rem_card/models/purchase.dart';

class MembershipService {
  final _http = HttpUtil();

  /// 获取会员计划列表
  Future<List<Membership>> getMembershipPlans() async {
    final response = await _http.get('/membership/plans');
    return (response as List).map((json) => Membership.fromJson(json)).toList();
  }

  /// 购买会员
  Future<Map<String, dynamic>> purchaseMembership(String membershipId, String paymentType) async {
    final response = await _http.post('/membership/purchase', data: {
      'membershipId': membershipId,
      'paymentType': paymentType,
    });
    return response;
  }

  /// 获取购买记录
  Future<List<Purchase>> getPurchaseHistory() async {
    final response = await _http.get('/membership/purchases');
    return (response as List).map((json) => Purchase.fromJson(json)).toList();
  }

  /// 初始化会员计划（仅管理员使用）
  Future<List<Membership>> initMembershipPlans() async {
    final response = await _http.post('/membership/init');
    return (response as List).map((json) => Membership.fromJson(json)).toList();
  }

  /// 查询订单状态
  Future<Map<String, dynamic>> checkOrderStatus(String orderId) async {
    final response = await _http.get('/membership/order-status/$orderId');
    return response;
  }
}
