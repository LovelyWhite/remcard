import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rem_card/models/user.dart';
import 'package:rem_card/services/auth_service.dart';
import 'package:rem_card/utils/toast_util.dart';

class UserController extends GetxController {
  final _authService = AuthService();
  final _user = Rxn<User>();
  final _isLoggedIn = false.obs;

  User? get user => _user.value;
  bool get isLoggedIn => _isLoggedIn.value;
  String get username => _user.value?.username ?? '';
  String get userId => _user.value?.id ?? '';
  DateTime? get vipExpireDate => _user.value?.vipExpireDate;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      _isLoggedIn.value = token != null;

      if (_isLoggedIn.value) {
        await refreshUserInfo();
      }
    } catch (e) {
      _isLoggedIn.value = false;
      _user.value = null;
    }
  }

  Future<void> setUserInfo(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final userData = user.toJson();
    await prefs.setString('username', userData['username']);
    await prefs.setString('userId', userData['id']);
    if (userData['vipExpireDate'] != null) {
      await prefs.setString('vipExpireDate', userData['vipExpireDate']);
    }
    _user.value = user;
    _isLoggedIn.value = true;
  }

  Future<void> clearUserInfo() async {
    await _authService.clearToken();
    _user.value = null;
    _isLoggedIn.value = false;
  }

  Future<void> login(String username, String password) async {
    try {
      if (username.isEmpty) {
        throw '用户名不能为空';
      }
      if (password.isEmpty) {
        throw '密码不能为空';
      }
      final result = await _authService.login(username, password);

      // 保存 token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', result.token);

      // 保存用户信息
      await setUserInfo(result.user);

      Get.back();
      ToastUtil.success('登录成功');
    } catch (e) {
      if (e is DioException) {
        ToastUtil.error(e.response?.data['message'] ?? '登录失败');
      } else {
        ToastUtil.error(e.toString());
      }
    }
  }

  Future<void> wechatLogin(String code) async {
    try {
      final result = await _authService.wechatLogin(code);

      // 保存 token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', result.token);

      // 保存用户信息
      await setUserInfo(result.user);

      Get.back();
      ToastUtil.success('登录成功');
    } catch (e) {
      print("微信登录失败: $e");
      if (e is DioException) {
        ToastUtil.error(e.response?.data['message'] ?? '微信登录失败');
      } else {
        ToastUtil.error(e.toString());
      }
    }
  }

  Future<void> register(String username, String password) async {
    try {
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
      final result = await _authService.register(username, password);
      // 保存 token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', result.token);

      // 保存用户信息
      await setUserInfo(result.user);

      Get.back();
      ToastUtil.success('注册成功');
    } catch (e) {
      if (e is DioException) {
        ToastUtil.error(e.response?.data['message'] ?? '注册失败');
      } else {
        ToastUtil.error(e.toString());
      }
    }
  }

  Future<void> refreshUserInfo() async {
    try {
      final user = await _authService.getUserInfo();
      await setUserInfo(user);
    } catch (e) {
      ToastUtil.error('用户状态已过期，请重新登录');
    }
  }
}
