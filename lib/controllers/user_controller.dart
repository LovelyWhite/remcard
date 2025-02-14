import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

class UserController extends GetxController {
  final _isLoggedIn = false.obs;
  final _username = ''.obs;
  final _userId = ''.obs;
  final _vipExpireDate = Rxn<DateTime>();
  final _dio = Dio(BaseOptions(baseUrl: 'http://10.0.0.199:3000/api'));

  bool get isLoggedIn => _isLoggedIn.value;
  String get username => _username.value;
  String get userId => _userId.value;
  DateTime? get vipExpireDate => _vipExpireDate.value;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    _isLoggedIn.value = token != null;
    
    if (_isLoggedIn.value) {
      _username.value = prefs.getString('username') ?? '';
      _userId.value = prefs.getString('userId') ?? '';
      final expireDate = prefs.getString('vipExpireDate');
      if (expireDate != null) {
        _vipExpireDate.value = DateTime.parse(expireDate);
      }
    }
  }

  Future<void> setUserInfo(Map<String, dynamic> userInfo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', userInfo['username']);
    await prefs.setString('userId', userInfo['id']);
    if (userInfo['vipExpireDate'] != null) {
      await prefs.setString('vipExpireDate', userInfo['vipExpireDate']);
      _vipExpireDate.value = DateTime.parse(userInfo['vipExpireDate']);
    }
    _username.value = userInfo['username'];
    _userId.value = userInfo['id'];
    _isLoggedIn.value = true;
  }

  Future<void> clearUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('username');
    await prefs.remove('userId');
    await prefs.remove('vipExpireDate');
    await prefs.remove('token');
    _username.value = '';
    _userId.value = '';
    _vipExpireDate.value = null;
    _isLoggedIn.value = false;
  }

  Future<void> login(String username, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'username': username,
        'password': password,
      });

      final token = response.data['token'];
      final user = response.data['user'];
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      setUserInfo(user);
      
      Get.back();
      Get.snackbar('成功', '登录成功');
    } catch (e) {
      Get.snackbar('错误', '登录失败：${e.toString()}');
    }
  }

  Future<void> getUserInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) {
        return;
      }

      _dio.options.headers['Authorization'] = 'Bearer $token';
      final response = await _dio.get('/auth/user-info');
      
      if (response.data['user'] != null) {
        setUserInfo(response.data['user']);
      }
    } catch (e) {
      rethrow;
    }
  }
} 