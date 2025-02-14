import 'package:dio/dio.dart';
import '../utils/http_util.dart';

class MembershipService {
  final HttpUtil _http = HttpUtil();

  // 获取会员计划列表
  Future<List<Map<String, dynamic>>> getMembershipPlans() async {
    try {
      final response = await _http.get('/membership/plans');
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      throw '获取会员计划失败';
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? '网络错误，请稍后重试';
    } catch (e) {
      throw '获取会员计划失败: $e';
    }
  }

  // 购买会员
  Future<Map<String, dynamic>> purchaseMembership(String membershipId) async {
    try {
      final response = await _http.post(
        '/membership/purchase',
        data: {'membershipId': membershipId},
      );
      if (response.statusCode == 201) {
        return response.data;
      }
      throw '购买失败';
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw '请先登录';
      }
      throw e.response?.data['message'] ?? '网络错误，请稍后重试';
    } catch (e) {
      throw '购买失败: $e';
    }
  }
} 