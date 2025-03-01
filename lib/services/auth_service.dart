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
    final response = await _http.post('/auth/login', data: {
      'username': username,
      'password': password,
    });

    return AuthResponse.fromJson(response);
  }

  /// 注册
  Future<AuthResponse> register(String username, String password) async {
    final response = await _http.post('/auth/register', data: {
      'username': username,
      'password': password,
    });

    return AuthResponse.fromJson(response);
  }

  /// 微信登录
  Future<AuthResponse> wechatLogin(String code) async {
    final response = await _http.post('/auth/wechat-login', data: {
      'code': code,
    });

    return AuthResponse.fromJson(response);
  }

  /// 获取用户信息
  Future<User> getUserInfo() async {
    final response = await _http.get('/auth/user-info');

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
