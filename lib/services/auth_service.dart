import 'package:dio/dio.dart';
import '../utils/http_util.dart';

class AuthService {
  final HttpUtil _http = HttpUtil();

  // 用户注册
  Future<Map<String, dynamic>> register(String username, String password) async {
    try {
      final response = await _http.post(
        '/auth/register',
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 201) {
        final token = response.data['token'];
        await HttpUtil.saveToken(token);
        return response.data;
      } else {
        throw '注册失败';
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw e.response?.data['message'] ?? '用户名已存在';
      }
      throw '网络错误，请稍后重试';
    } catch (e) {
      throw '注册失败: $e';
    }
  }

  // 用户登录
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _http.post(
        '/auth/login',
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final token = response.data['token'];
        await HttpUtil.saveToken(token);
        return response.data;
      } else {
        throw '登录失败';
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw e.response?.data['message'] ?? '用户名或密码错误';
      }
      throw '网络错误，请稍后重试';
    } catch (e) {
      throw '登录失败: $e';
    }
  }

  // 退出登录
  Future<void> logout() async {
    await HttpUtil.clearToken();
  }
} 