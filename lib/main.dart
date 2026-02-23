import 'package:flutter/material.dart';
import 'package:fluwx/fluwx.dart';
import 'package:get/get.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'pages/home_page.dart';
import 'pages/help_page.dart';
import 'pages/profile_page.dart';
import 'controllers/user_controller.dart';
import 'package:flutter/services.dart';
import 'controllers/recharge_controller.dart';
import 'dart:async';
import 'package:rem_card/utils/error_util.dart';

// 添加卡牌数据模型
class CardInfo {
  final String face;
  int count;
  CardInfo(this.face, this.count);
}

class AppConst {
  static const String appName = '记牌器';
  static const double overlayHeight = 130;
}

// 添加颜色常量
class AppColors {
  static const Color primary = Color(0xFF1B9D89);
  static const Color primaryTransparent = Color(0xCC1B9D89); // 80% 透明度
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color red = Colors.red;
  static const Color divider = Color(0xFFE0E0E0); // 灰色分割线
}

@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(OverlayController()); // 初始化 OverlayController
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: OverlayWindow(),
  ));
}

void main() {
  // 设置全局错误处理
  FlutterError.onError = (FlutterErrorDetails details) {
    // 获取 widget build 过程中出现的异常错误
    ErrorUtil.reportErrorAndLog(details);
  };

  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      Get.put(MainPageController()); // 初始化 MainPageController
      Get.put(UserController()); // 初始化 UserController
      _initFluwx();
      // 初始化微信支付回调管理器
      WechatPaymentManager().init();

      runApp(const MyApp());
    },
    (error, stackTrace) {
      // 捕获未被catch的异常
      ErrorUtil.reportErrorAndLog(ErrorUtil.makeDetails(error, stackTrace));
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1B9D89),
        scaffoldBackgroundColor: const Color(0xFFF5F5F3),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B9D89),
        ),
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

_initFluwx() async {
  Fluwx fluwx = Fluwx();
  await fluwx.registerApi(
    appId: 'wx9f1b1c1e44a0b5ae',
    doOnAndroid: true,
    doOnIOS: false,
  );
  var result = await fluwx.isWeChatInstalled;
  debugPrint('WeChat is installed: $result');
}

class _MainPageState extends State<MainPage> {
  final controller = Get.find<MainPageController>();
  final List<Widget> _pages = [
    const HelpPage(),
    const HomePage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('好记性'),
        centerTitle: false,
        backgroundColor: const Color(0xFFF5F5F3),
        elevation: 0, // 移除阴影
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('权限管理'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading:
                            const Icon(Icons.battery_charging_full_outlined),
                        title: const Text('省电策略'),
                        trailing: TextButton(
                          child: const Text('设置'),
                          onPressed: () {
                            openAppSettings();
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.window_outlined),
                        title: const Text('悬浮窗权限'),
                        trailing: TextButton(
                          child: const Text('设置'),
                          onPressed: () async {
                            if (!await FlutterOverlayWindow
                                .isPermissionGranted()) {
                              await FlutterOverlayWindow.requestPermission();
                            }
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      child: const Text('关闭'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('退出应用'),
                  content: const Text('确定要退出应用吗？'),
                  actions: [
                    TextButton(
                      child: const Text('取消'),
                      onPressed: () => Navigator.pop(context),
                    ),
                    TextButton(
                      child: const Text('确定'),
                      onPressed: () {
                        Navigator.pop(context);
                        exit(0);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() => _pages[controller.currentIndex]),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: controller.currentIndex,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF1B9D89),
          unselectedItemColor: Colors.grey,
          onTap: controller.changePage,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.help_outline),
              label: '帮助',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: '首页',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: '我的',
            ),
          ],
        ),
      ),
    );
  }
}
