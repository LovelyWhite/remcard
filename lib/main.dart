import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'pages/home_page.dart';
import 'pages/help_page.dart';
import 'pages/profile_page.dart';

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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1B9D89),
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

class _MainPageState extends State<MainPage> {
  int _currentIndex = 1;
  final List<Widget> _pages = [
    const HelpPage(),
    const HomePage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('记牌器'),
        centerTitle: true,
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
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
            color: Color(0xCC1B9D89),
          ),
          child: const Center(
            child: Icon(
              Icons.visibility,
              color: Colors.white,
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
          color: Color(0xCC1B9D89),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: controller.toggleOverlay,
              child: Container(
                width: 44,
                decoration: const BoxDecoration(
                  color: Color(0xCC1B9D89),
                ),
                child: const Center(
                  child: Icon(
                    Icons.visibility_off,
                    color: Colors.white,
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
                      color: Colors.white,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          card.face,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          height: 1,
                          color: const Color(0xFFE0E0E0),
                        ),
                        Text(
                          card.count.toString(),
                          style: const TextStyle(
                            color: Colors.red,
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
