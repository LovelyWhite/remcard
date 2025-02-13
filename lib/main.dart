import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:get/get.dart';

// 添加卡牌数据模型
class CardInfo {
  final String face;
  int count;
  CardInfo(this.face, this.count);
}

// 添加卡牌数据列表
final List<CardInfo> cardList = [
  CardInfo('B', 1),
  CardInfo('S', 1),
  CardInfo('2', 4),
  CardInfo('A', 4),
  CardInfo('K', 4),
  CardInfo('Q', 4),
  CardInfo('J', 4),
  CardInfo('10', 4),
  CardInfo('9', 4),
  CardInfo('8', 4),
  CardInfo('7', 4),
  CardInfo('6', 4),
  CardInfo('5', 4),
  CardInfo('4', 4),
  CardInfo('3', 4),
];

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
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: OverlayWindow(),
  ));
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final isOverlayActive = false.obs;

  Future<void> toggleOverlay() async {
    if (!await FlutterOverlayWindow.isPermissionGranted()) {
      await FlutterOverlayWindow.requestPermission();
    } else {
      if (await FlutterOverlayWindow.isActive()) {
        FlutterOverlayWindow.closeOverlay();
        isOverlayActive.value = false;
      } else {
        FlutterOverlayWindow.showOverlay(
          enableDrag: false,
          overlayTitle: AppConst.appName,
          overlayContent: "展示记牌器",
          flag: OverlayFlag.focusPointer,
          visibility: NotificationVisibility.visibilityPublic,
          positionGravity: PositionGravity.left,
          height: AppConst.overlayHeight.toInt(),
          alignment: OverlayAlignment.bottomLeft,
          startPosition: const OverlayPosition(0, 0),
        );
        isOverlayActive.value = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text(AppConst.appName)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Obx(() => Container(
                    width: 200,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30), // 圆角
                      gradient: LinearGradient(
                        // 渐变背景
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.5),
                          spreadRadius: 2,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        onTap: toggleOverlay,
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isOverlayActive.value
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: AppColors.white,
                                size: 24,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                isOverlayActive.value ? '关闭记牌器' : '开启记牌器',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class OverlayController extends GetxController {
  final isVisible = true.obs;
  final cardListRx = <CardInfo>[].obs;

  @override
  void onInit() {
    super.onInit();
    cardListRx.value = cardList;
  }

  void toggleOverlay() {
    isVisible.value = !isVisible.value;
  }

  void updateCardCount(String face, int count) {
    final cardIndex = cardListRx.indexWhere((card) => card.face == face);
    if (cardIndex != -1) {
      cardListRx[cardIndex].count = count;
      cardListRx.refresh();
    }
  }
}

class OverlayWindow extends StatefulWidget {
  const OverlayWindow({super.key});

  @override
  State<OverlayWindow> createState() => _OverlayWindowState();
}

class _OverlayWindowState extends State<OverlayWindow> {
  final controller = Get.put(OverlayController());

  Widget _buildMinimizedOverlay() {
    return Align(
      alignment: Alignment.bottomLeft,
      child: GestureDetector(
        onTap: controller.toggleOverlay,
        child: Container(
          width: 44,
          decoration: const BoxDecoration(
            color: AppColors.primaryTransparent,
          ),
          child: const Center(
            child: Icon(
              Icons.visibility,
              color: AppColors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFullOverlay() {
    return Align(
      alignment: Alignment.bottomLeft,
      child: Container(
        width: 23 * controller.cardListRx.length.toDouble() + 44.5,
        decoration: const BoxDecoration(
          color: AppColors.primaryTransparent,
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: controller.toggleOverlay,
              child: Container(
                width: 44,
                decoration: const BoxDecoration(
                  color: AppColors.primaryTransparent,
                ),
                child: const Center(
                  child: Icon(
                    Icons.visibility_off,
                    color: AppColors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (var card in controller.cardListRx)
                  Container(
                    width: 22,
                    margin: const EdgeInsets.symmetric(
                        horizontal: 0.5, vertical: 0.5),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          card.face,
                          style: const TextStyle(
                            color: AppColors.black,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          height: 1,
                          color: AppColors.divider,
                        ),
                        Text(
                          card.count.toString(),
                          style: const TextStyle(
                            color: AppColors.red,
                            fontSize: 10,
                          ),
                        )
                      ],
                    ),
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => SizedBox(
        width: cardList.length * 22,
        height: AppConst.overlayHeight,
        child: controller.isVisible.value
            ? _buildFullOverlay()
            : _buildMinimizedOverlay()));
  }
}
