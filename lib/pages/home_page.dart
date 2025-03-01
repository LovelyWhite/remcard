import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:get/get.dart';
import 'package:flutter_image_card_info/flutter_image_card_info.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:screen_capture_plugin/screen_capture_plugin.dart';
import 'package:path_provider/path_provider.dart';
import '../controllers/user_controller.dart';
import 'dart:async';
import '../utils/isolate_util.dart';
import 'package:rem_card/utils/toast_util.dart';

class MainPageController extends GetxController {
  final _currentIndex = 1.obs;

  int get currentIndex => _currentIndex.value;

  void changePage(int index) {
    _currentIndex.value = index;
  }
}

final Map<String, int> initCardCount = {
  '大': 2,
  '小': 2,
  '2': 8,
  'A': 8,
  'K': 8,
  'Q': 8,
  'J': 8,
  '10': 8,
  '9': 8,
  '8': 8,
  '7': 8,
  '6': 8,
  '5': 8,
  '4': 8,
  '3': 8,
};

class OverlayController extends GetxController {
  final isVisible = true.obs;

  final cardCountMapRx = Map.from(initCardCount).obs;
  final screenShot = Rxn<Uint8List>();

  // 添加存储各家出牌信息的变量
  final RxList<String> leftPlayedCards = <String>[].obs; // 上家
  final RxList<String> rightPlayedCards = <String>[].obs; // 下家
  final RxList<String> upPlayedCards = <String>[].obs; // 对家

  @override
  void onInit() {
    super.onInit();
    _setupMessageListener();
  }

  @override
  void onClose() {
    screenShot.value = null;
    super.onClose();
  }

  void toggleOverlay() {
    isVisible.value = !isVisible.value;
    if (isVisible.value) {
      FlutterOverlayWindow.resizeOverlay(WindowSize.matchParent, 50, false);
    } else {
      FlutterOverlayWindow.resizeOverlay(50, 50, false);
    }
  }

  void updateCardCount(String face, int count) {
    cardCountMapRx[face] = count;
    cardCountMapRx.refresh();
  }

  void init() {
    cardCountMapRx.value = Map.from(initCardCount);
    leftPlayedCards.value = [];
    rightPlayedCards.value = [];
    upPlayedCards.value = [];
    cardCountMapRx.refresh();
  }

  void subtractCardCount(String face, int count) {
    cardCountMapRx[face] = cardCountMapRx[face]! - count;
    if (cardCountMapRx[face]! < 0) {
      cardCountMapRx[face] = 0;
    }
    cardCountMapRx.refresh();
  }

  void updateScreenshot(Uint8List imageBytes) {
    try {
      screenShot.value = imageBytes;
    } catch (e) {
      print('更新截图失败: $e');
    }
  }

  void _setupMessageListener() {
    FlutterOverlayWindow.overlayListener.listen((event) {
      if (event == null) return;
      try {
        final Map<String, dynamic> message = event as Map<String, dynamic>;
        if (message['type'] == 'card_update') {
          final Map<String, dynamic> data =
              message['data'] as Map<String, dynamic>;
          data.forEach((key, value) {
            updateCardCount(key, value as int);
          });
        }
        if (message['type'] == 'subtract_card') {
          final Map<String, dynamic> data =
              message['data'] as Map<String, dynamic>;
          data.forEach((key, value) {
            subtractCardCount(key, value as int);
          });
          final String cardType = message['cardType'] as String;
          print('cardType: $cardType');
          StringBuffer result = StringBuffer();
          data.forEach((key, value) {
            print('key: $key, value: $value');
            for (int i = 0; i < value; i++) {
              result.write(key);
            }
          });
          String concatenatedString = result.toString();
          if (cardType == 'left') {
            leftPlayedCards.add(concatenatedString);
          } else if (cardType == 'right') {
            rightPlayedCards.add(concatenatedString);
          } else if (cardType == 'up') {
            upPlayedCards.add(concatenatedString);
          }
        }
        if (message['type'] == 'init_card_count') {
          init();
        }
      } catch (e) {
        print('处理悬浮窗消息失败: $e');
      }
    });
  }
}

class OverlayWindow extends StatefulWidget {
  const OverlayWindow({super.key});

  @override
  State<OverlayWindow> createState() => _OverlayWindowState();
}

class _OverlayWindowState extends State<OverlayWindow> {
  final controller = Get.find<OverlayController>();

  Widget _buildMinimizedOverlay() {
    return Align(
      alignment: Alignment.bottomLeft,
      child: GestureDetector(
        onTap: controller.toggleOverlay,
        child: Container(
          width: 50,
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
        padding: const EdgeInsets.symmetric(vertical: 1),
        decoration: const BoxDecoration(
          color: Color(0xCC1B9D89),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: controller.toggleOverlay,
              child: Container(
                width: 50,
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
            for (var card in controller.cardCountMapRx.entries)
              Container(
                width: 22,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    right: BorderSide(
                      color: Colors.grey,
                      width: 0.5,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      card.key ?? '',
                      strutStyle: const StrutStyle(
                        leading: 0.5,
                        forceStrutHeight: true,
                      ),
                      style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontFamily: 'cqkjyuan',
                          decoration: TextDecoration.none),
                    ),
                    Container(
                      height: 0.5,
                      width: 22,
                      color: Colors.grey,
                    ),
                    Text(
                      card.value?.toString() ?? '0',
                      strutStyle: const StrutStyle(
                        leading: 0.5,
                        forceStrutHeight: true,
                      ),
                      style: const TextStyle(
                        color: Color.fromARGB(232, 244, 67, 54),
                        fontSize: 14,
                        fontFamily: 'cqkjyuan',
                        decoration: TextDecoration.none,
                      ),
                    )
                  ],
                ),
              ),
            Expanded(
              child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  child: Flex(
                    direction: Axis.vertical,
                    children: [
                      Obx(() => _buildPlayerCardInfo(
                          '上', controller.leftPlayedCards)),
                      Container(
                        height: 0.5,
                        color: const Color(0xFF1B9D89),
                      ),
                      Obx(() => _buildPlayerCardInfo(
                          '下', controller.rightPlayedCards)),
                      Container(
                        height: 0.5,
                        color: const Color(0xFF1B9D89),
                      ),
                      Obx(() =>
                          _buildPlayerCardInfo('对', controller.upPlayedCards)),
                    ],
                  )),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerCardInfo(String player, List<String> cards) {
    return Flexible(
        child: Row(
      children: [
        Container(
          width: 40,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF1B9D89),
          ),
          child: Text(
            '$player${cards.length}',
            style: const TextStyle(
              fontFamily: 'cqkjyuan',
              color: Colors.white,
              fontSize: 11,
              decoration: TextDecoration.none,
            ),
          ),
        ),
        Wrap(
          children: cards
              .map((card) => Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text("·",
                          style: TextStyle(
                            fontFamily: 'cqkjyuan',
                            color: Color(0xFF1B9D89),
                            fontSize: 12,
                            decoration: TextDecoration.none,
                          )),
                      Text(
                        card,
                        style: const TextStyle(
                          fontFamily: 'cqkjyuan',
                          color: Colors.black,
                          fontSize: 12,
                          decoration: TextDecoration.none,
                        ),
                      )
                    ],
                  ))
              .toList(),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => controller.isVisible.value
        ? _buildFullOverlay()
        : _buildMinimizedOverlay());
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
  final List<String> resultList = [];
  bool isGameStart = false;
  String myString = "";
  String upString = "";
  String downString = "";
  String leftString = "";
  String rightString = "";
  final screenShot = Rxn<Uint8List>();
  Timer? _captureTimer;
  int recognizerLock = 0;
  @override
  void initState() {
    super.initState();
    _initRecognizer();
    _getUserInfo();
  }

  @override
  void dispose() {
    _captureTimer?.cancel();
    _releaseRecognizer();
    ScreenCapturePlugin.stopScreenCapture();
    screenShot.value = null;
    super.dispose();
  }

  Future<void> _initRecognizer() async {
    recognizerLock = await FlutterImageCardInfo.initRecognizer();
    if (recognizerLock == 0) {
      print("初始化失败");
      return;
    }
  }

  Future<void> _releaseRecognizer() async {
    await FlutterImageCardInfo.releaseRecognizer(recognizerLock);
  }

  Future<void> _getUserInfo() async {
    final userController = Get.find<UserController>();
    if (userController.isLoggedIn) {
      try {
        await userController.refreshUserInfo();
      } catch (e) {
        ToastUtil.error('获取用户信息失败，请重新登录');
      }
    }
  }

  Widget _buildQuestionItem(String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: const Color(0xFFE0E0E0),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildGameItem(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          color: Color(0xFF1B9D89),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void updateScreenshot(Uint8List imageBytes) {
    if (mounted) {
      screenShot.value = imageBytes;
    }
  }

  void _parseResult(String result) {
    if (result.isEmpty) {
      return;
    }
    try {
      final jsonResult = jsonDecode(result);
      if (myString.isEmpty &&
          jsonResult['my'].isNotEmpty &&
          jsonResult['my'].length > 24) {
        print("gameStart");
        myString = jsonResult['my'];
        IsolateUtil.subtractCardUpdate(myString, "my");
        isGameStart = true;
      }
      if (!isGameStart) {
        return;
      }
      if (jsonResult['my'].isEmpty && myString.isNotEmpty) {
        myString = "";
        isGameStart = false;
        IsolateUtil.initCardCount();
        print("gameEnd");
      }
      if (jsonResult['up'].isNotEmpty && upString != jsonResult['up']) {
        upString = jsonResult['up'];
        IsolateUtil.subtractCardUpdate(upString, "up");
      } else if (jsonResult['down'].isNotEmpty &&
          downString != jsonResult['down']) {
        downString = jsonResult['down'];
        IsolateUtil.subtractCardUpdate(downString, "down");
      } else if (jsonResult['left'].isNotEmpty &&
          leftString != jsonResult['left']) {
        leftString = jsonResult['left'];
        IsolateUtil.subtractCardUpdate(leftString, "left");
      } else if (jsonResult['right'].isNotEmpty &&
          rightString != jsonResult['right']) {
        rightString = jsonResult['right'];
        IsolateUtil.subtractCardUpdate(rightString, "right");
      }
    } catch (e) {
      print('解析结果失败: $e');
    }
  }

  Future<void> _toggleOverlay() async {
    if (await FlutterOverlayWindow.isActive()) {
      _captureTimer?.cancel();
      FlutterOverlayWindow.closeOverlay();
      ScreenCapturePlugin.stopScreenCapture();
      screenShot.value = null;
      isOverlayActive.value = false;
      // 保存结果到文件
      if (resultList.isNotEmpty) {
        try {
          // 使用应用专属目录
          final directory = await getApplicationDocumentsDirectory();
          final remCardDir = Directory('${directory.path}/rem_card');
          if (!await remCardDir.exists()) {
            await remCardDir.create(recursive: true);
          }
          final file = File(
              '${remCardDir.path}/card_records_${DateTime.now().millisecondsSinceEpoch}.json');
          await file.writeAsString(
              jsonEncode({
                'records': resultList,
                'timestamp': DateTime.now().toIso8601String(),
              }),
              mode: FileMode.writeOnly);
          resultList.clear();
          print('保存记录成功' + file.path);
        } catch (e) {
          print('保存记录失败: $e');
        }
      }
    } else {
      final userController = Get.find<UserController>();

      // 检查是否登录
      if (!userController.isLoggedIn) {
        ToastUtil.error('请先登录');
        return;
      }

      // 检查会员是否到期
      final now = DateTime.now();
      final vipExpireDate = userController.vipExpireDate;
      if (vipExpireDate == null || vipExpireDate.isBefore(now)) {
        ToastUtil.error('您的会员已到期，请续费');
        return;
      }

      // 检查存储权限
      if (Platform.isAndroid) {
        final status = await Permission.storage.status;
        if (!status.isGranted) {
          final result = await Permission.storage.request();
          if (!result.isGranted) {
            ToastUtil.error('需要存储权限才能保存记录');
            return;
          }
        }
      }

      if (!await FlutterOverlayWindow.isPermissionGranted()) {
        await FlutterOverlayWindow.requestPermission();
      }

      var started = await ScreenCapturePlugin.startScreenCapture(
        interval: 0.5,
        onCapture: (imageBytes) async {
          String? result = await FlutterImageCardInfo.recognizeImage(
              imageBytes, recognizerLock);
          result =
              "{\"down\":\"\",\"left\":\"A\",\"my\":\"3333444455556666777788889\",\"right\":\"1\",\"up\":\"2\"}";
          print("result: $result");
          resultList.add(result ?? "");
          _parseResult(result ?? "");
        },
      );
      if (started) {
        await FlutterOverlayWindow.showOverlay(
          overlayTitle: "好记性",
          overlayContent: "展示记牌器",
          enableDrag: false,
          positionGravity: PositionGravity.left,
          startPosition: const OverlayPosition(0, 0),
          alignment: OverlayAlignment.bottomLeft,
          visibility: NotificationVisibility.visibilityPublic,
          height: 138,
        );
        isOverlayActive.value = true;
        IsolateUtil.initCardCount();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '常见问题:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildQuestionItem('如何使用', () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('如何使用'),
                              content: const Text(
                                  '只需一步，点击【启动】按钮后根据提示操作，启动后回到游戏中即可开始记牌。'),
                              actions: [
                                TextButton(
                                  child: const Text('知道了'),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ],
                            ),
                          );
                        }),
                        _buildQuestionItem('无法启动', () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('无法启动'),
                              content: const Text('长按手机电源键重启手机即可解决'),
                              actions: [
                                TextButton(
                                  child: const Text('知道了'),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ],
                            ),
                          );
                        }),
                        _buildQuestionItem('闪退弹窗消失', () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('闪退弹窗消失'),
                              content: const Text('请确认权限已开启。'),
                              actions: [
                                TextButton(
                                  child: const Text('知道了'),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ],
                            ),
                          );
                        }),
                        _buildQuestionItem('更多', () {
                          Get.find<MainPageController>().changePage(0);
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '选择游戏和玩法:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildGameItem('哈灵斗地主'),
                        _buildGameItem('上海斗地主'),
                      ],
                    ),
                    Obx(() => screenShot.value != null
                        ? Container(
                            width: 100,
                            height: 100,
                            margin: const EdgeInsets.all(0.5),
                            child: Image.memory(
                              screenShot.value!,
                              fit: BoxFit.contain,
                              width: 100,
                              height: 100,
                            ),
                          )
                        : const SizedBox(width: 1, height: 0)),
                  ],
                ),
              ),
              const SizedBox(height: 100), // 为底部按钮留出空间
            ],
          ),
        ),
      ),
      floatingActionButton: GestureDetector(
        onTap: _toggleOverlay,
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF1B9D89),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1B9D89).withOpacity(0.3),
                spreadRadius: 2,
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Obx(() => Center(
                child: Text(
                  isOverlayActive.value ? '停止' : '启动',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
