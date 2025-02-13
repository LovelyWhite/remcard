import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_card_info/flutter_image_card_info.dart';
import 'package:permission_handler/permission_handler.dart';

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
        height: 130,
        child: controller.isVisible.value
            ? _buildFullOverlay()
            : _buildMinimizedOverlay()));
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final isOverlayActive = false.obs;
  final isLoading = false.obs;
  FlutterImageCardInfo? _cardInfo = FlutterImageCardInfo();
  final ImagePicker _picker = ImagePicker();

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
          overlayTitle: "记牌器",
          overlayContent: "展示记牌器",
          flag: OverlayFlag.focusPointer,
          visibility: NotificationVisibility.visibilityPublic,
          positionGravity: PositionGravity.left,
          height: 130,
          alignment: OverlayAlignment.bottomLeft,
          startPosition: const OverlayPosition(0, 0),
        );
        isOverlayActive.value = true;
      }
    }
  }

  Future<void> recognizeImageFromCamera() async {
    final String? result = await _cardInfo?.recognizeImage("test.jpg");
    print('result: $result');
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Obx(() => Container(
                width: 200,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1B9D89),
                      const Color(0xFF1B9D89).withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1B9D89).withOpacity(0.5),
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
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isOverlayActive.value ? '关闭记牌器' : '开启记牌器',
                            style: const TextStyle(
                              color: Colors.white,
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
          const SizedBox(height: 20),
          Container(
            width: 200,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1B9D89),
                  const Color(0xFF1B9D89).withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1B9D89).withOpacity(0.5),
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
                onTap: recognizeImageFromCamera,
                child: Center(
                  child: Obx(() => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isLoading.value)
                            const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          else
                            const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 24,
                            ),
                          const SizedBox(width: 10),
                          Text(
                            isLoading.value ? '识别中...' : '识别扑克牌',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
} 