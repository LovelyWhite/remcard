import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluwx/fluwx.dart';
import '../controllers/user_controller.dart';
import '../utils/toast_util.dart';

class LoginController extends GetxController {
  final _isLogin = true.obs;
  final _isLoading = false.obs;
  final _isWechatLoading = false.obs;
  final formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool get isLogin => _isLogin.value;
  bool get isLoading => _isLoading.value;
  bool get isWechatLoading => _isWechatLoading.value;

  @override
  void onInit() {
    super.onInit();
    _registerWxAuthResponse();
  }

  void _registerWxAuthResponse() {
    Fluwx().addSubscriber((response) async {
      if (response is WeChatAuthResponse) {
        if (response.errCode == 0) {
          // 微信授权成功，获取到code
          final code = response.code;
          _isWechatLoading.value = true;
          try {
            final controller = Get.find<UserController>();
            // 调用后端接口，用code换取用户信息
            await controller.wechatLogin(code!);
          } finally {
            _isWechatLoading.value = false;
          }
        } else {
          ToastUtil.error('微信登录失败: ${response.errStr}');
        }
      }
    });
  }

  Future<void> wechatLogin() async {
    _isWechatLoading.value = true;
    try {
      await Fluwx().authBy(
        which: NormalAuth(
          scope: "snsapi_userinfo",
          state: DateTime.now().millisecondsSinceEpoch.toString(),
        ),
      );
    } catch (e) {
      ToastUtil.error('启动微信登录失败: $e');
    } finally {
      _isWechatLoading.value = false;
    }
  }

  void toggleLoginMode() {
    _isLogin.value = !_isLogin.value;
  }

  Future<void> submitForm() async {
    if (formKey.currentState!.validate()) {
      _isLoading.value = true;
      try {
        final controller = Get.find<UserController>();
        if (isLogin) {
          await controller.login(
            usernameController.text,
            passwordController.text,
          );
        } else {
          await controller.register(
            usernameController.text,
            passwordController.text,
          );
        }
      } finally {
        _isLoading.value = false;
      }
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(controller.isLogin ? '登录' : '注册')),
        centerTitle: false,
        backgroundColor: const Color(0xFFF5F5F3),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: controller.usernameController,
                        decoration: const InputDecoration(
                          labelText: '用户名',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '请输入用户名';
                          }
                          if (value.length < 3) {
                            return '用户名至少3个字符';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: controller.passwordController,
                        decoration: const InputDecoration(
                          labelText: '密码',
                          border: OutlineInputBorder(),
                        ),
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '请输入密码';
                          }
                          if (value.length < 6) {
                            return '密码至少6个字符';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: Obx(() => ElevatedButton(
                              onPressed: controller.isLoading
                                  ? null
                                  : controller.submitForm,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1B9D89),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: controller.isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : Text(
                                      controller.isLogin ? '登录' : '注册',
                                      style: const TextStyle(fontSize: 16),
                                    ),
                            )),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: Obx(() => ElevatedButton.icon(
                              onPressed: controller.isWechatLoading
                                  ? null
                                  : controller.wechatLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF07C160),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: controller.isWechatLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                            Colors.white),
                                      ),
                                    )
                                  : const Icon(Icons.wechat),
                              label: const Text(
                                '微信登录',
                                style: TextStyle(fontSize: 16),
                              ),
                            )),
                      ),
                      const SizedBox(height: 16),
                      Obx(() => TextButton(
                            onPressed: controller.isLoading
                                ? null
                                : controller.toggleLoginMode,
                            child: Text(
                              controller.isLogin ? '没有账号？点击注册' : '已有账号？点击登录',
                              style: const TextStyle(
                                color: Color(0xFF1B9D89),
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
