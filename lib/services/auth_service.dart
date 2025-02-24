import 'package:rem_card/utils/http_util.dart';
import 'package:rem_card/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 认证响应数据模型
class AuthResponse {
  final String token;
  final User user;

  AuthResponse({required this.token, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'],
      user: User.fromJson(json['user']),
    );
  }
}

/// 认证服务
class AuthService {
  final _http = HttpUtil();

  /// 登录
  Future<AuthResponse> login(String username, String password) async {
    if (username.isEmpty) {
      throw '用户名不能为空';
    }
    if (password.isEmpty) {
      throw '密码不能为空';
    }

    final response = await _http.post('/auth/login', data: {
      'username': username,
      'password': password,
    });
    if (response['token'] == null || response['user'] == null) {
      throw '登录失败：服务器返回数据格式错误';
    }

    return AuthResponse.fromJson(response);
  }

  /// 注册
  Future<AuthResponse> register(String username, String password) async {
    // 验证用户名
    if (username.isEmpty) {
      throw '用户名不能为空';
    }
    if (username.length < 3) {
      throw '用户名至少需要3个字符';
    }

    // 验证密码
    if (password.isEmpty) {
      throw '密码不能为空';
    }
    if (password.length < 6) {
      throw '密码至少需要6个字符';
    }

    final response = await _http.post('/auth/register', data: {
      'username': username,
      'password': password,
    });

    if (response['token'] == null || response['user'] == null) {
      throw '注册失败：服务器返回数据格式错误';
    }

    return AuthResponse.fromJson(response);
  }

  /// 获取用户信息
  Future<User> getUserInfo() async {
    final response = await _http.get('/auth/user-info');

    if (response['user'] == null) {
      throw '获取用户信息失败：服务器返回数据格式错误';
    }

    return User.fromJson(response['user']);
  }

  // 保存token
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // 清除token
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}
