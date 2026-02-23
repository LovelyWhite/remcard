import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/user_controller.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'recharge_view.dart';
import 'package:rem_card/utils/toast_util.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Widget _buildUserInfo() {
    final userController = Get.find<UserController>();

    return Obx(() {
      final isLoggedIn = userController.isLoggedIn;

      return InkWell(
        onTap: isLoggedIn ? null : () => _handleLogin(),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: const ClipOval(
                  child: Icon(
                    Icons.person_outline,
                    size: 30,
                    color: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isLoggedIn) ...[
                      Text(
                        userController.username,
                        style: const TextStyle(
                          fontSize: 20,
                          overflow: TextOverflow.ellipsis,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Text(
                            'ID:',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              userController.userId,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(
                              text: userController.userId,
                            )).then((_) {
                              ToastUtil.success('复制成功');
                            });
                          },
                          child: const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text(
                              '复制ID',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ] else
                      const Text(
                        '点击登录',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.black54,
                        ),
                      ),
                  ],
                ),
              ),
              if (!isLoggedIn)
                const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildVipInfo() {
    final userController = Get.find<UserController>();
    final isRefreshing = false.obs;

    return Obx(() {
      final isLoggedIn = userController.isLoggedIn;
      final vipExpireDate = userController.vipExpireDate;
      final now = DateTime.now();
      final isExpired = vipExpireDate == null || vipExpireDate.isBefore(now);
      final dateFormatter = DateFormat('yyyy-MM-dd HH:mm:ss');

      String getExpiryText() {
        if (vipExpireDate == null) return '未开通';
        final formattedDate = dateFormatter.format(vipExpireDate);
        return isExpired ? '$formattedDate(已到期)' : formattedDate;
      }

      Future<void> handleRefresh() async {
        if (!isLoggedIn || isRefreshing.value) return;

        isRefreshing.value = true;
        try {
          await userController.refreshUserInfo();
          ToastUtil.success('刷新成功');
        } catch (e) {
          ToastUtil.error('刷新失败');
        } finally {
          isRefreshing.value = false;
        }
      }

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.card_membership,
                  color: Colors.amber,
                ),
                const SizedBox(width: 8),
                const Text(
                  '我的会员',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  isLoggedIn ? '' : ' 未登录',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: handleRefresh,
                  child: Row(
                    children: [
                      if (isRefreshing.value)
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.grey),
                          ),
                        )
                      else
                        const Icon(
                          Icons.refresh,
                          size: 14,
                          color: Colors.grey,
                        ),
                      const SizedBox(width: 4),
                      const Text(
                        '刷新',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isLoggedIn) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '已购游戏记牌',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '会员到期时间',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          '全部',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          maxLines: 1,
                          getExpiryText(),
                          style: TextStyle(
                            fontSize: 14,
                            color: isExpired ? Colors.red : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () {
                    Get.to(() => const RechargeView());
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B9D89),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '充值',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildMenuItem(String title, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: Colors.black87, size: 20),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    final result = await Get.to(() => const LoginPage());
    if (result == true) {
      Get.find<UserController>().checkLoginStatus();
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final authService = AuthService();
      await authService.clearToken();
      await Get.find<UserController>().clearUserInfo();
    }
  }

  @override
  Widget build(BuildContext context) {
    final userController = Get.find<UserController>();

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 10),
          _buildUserInfo(),
          Obx(() {
            if (userController.isLoggedIn) {
              return _buildVipInfo();
            }
            return const SizedBox.shrink();
          }),
          _buildMenuItem('分享给朋友', Icons.share_outlined, () async {
            final Uri url = Uri.parse('https://hjx.suxitech.cn');
            if (!await launchUrl(url)) {
              ToastUtil.error('无法打开链接');
            }
          }),
          _buildMenuItem('导出测试数据', Icons.file_present_outlined, () async {
            // Show progress dialog
            final progress = 0.0.obs;
            final currentFile = ''.obs;

            Get.dialog(
              WillPopScope(
                onWillPop: () async => false,
                child: Obx(() => AlertDialog(
                      title: const Text(
                        '导出中，请不要离开应用',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          LinearProgressIndicator(
                            value: progress.value,
                            backgroundColor: Colors.grey[200],
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF1B9D89)),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${(progress.value * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(fontSize: 16),
                          ),
                          if (currentFile.value.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              '正在处理: ${currentFile.value}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    )),
              ),
              barrierDismissible: false,
            );

            // Get storage directory
            final directory = await getExternalStorageDirectory();
            if (directory == null) {
              Get.back(); // Close progress dialog
              ToastUtil.error('无法获取存储目录');
              return;
            }

            final remCardDir = Directory('${directory.path}/rem_card');
            if (!await remCardDir.exists()) {
              await remCardDir.create(recursive: true);
            }

            try {
              final timestamp = DateTime.now().millisecondsSinceEpoch;
              var zipFilePath =
                  '${directory.path}/v1.0.8rem_card_backup_$timestamp.zip';

              // Create ZipFileEncoder
              final zipEncoder = ZipFileEncoder();
              zipEncoder.create(zipFilePath);

              // Process records directory
              final recordsDir = Directory('${remCardDir.path}');
              if (await recordsDir.exists()) {
                final recordFiles = await recordsDir
                    .list(recursive: true)
                    .where((entity) => entity is File)
                    .map((entity) => entity as File)
                    .toList();

                final totalFiles = recordFiles.length;
                var processedFiles = 0;

                // Add record files to zip
                for (final file in recordFiles) {
                  currentFile.value = file.path.split('/').last;
                  final relativePath =
                      file.path.substring(recordsDir.path.length + 1);
                  await zipEncoder.addFile(file, relativePath);
                  processedFiles++;
                  progress.value = processedFiles /
                      (totalFiles * 2); // Half progress for records
                }
              }

              // Process screenshots directory
              final screenshotsDir =
                  Directory('${remCardDir.path}/screenshots');
              if (await screenshotsDir.exists()) {
                final screenshotFiles = await screenshotsDir
                    .list(recursive: true)
                    .where((entity) => entity is File)
                    .map((entity) => entity as File)
                    .toList();

                final totalFiles = screenshotFiles.length;
                var processedFiles = 0;

                // Add screenshot files to zip
                for (final file in screenshotFiles) {
                  currentFile.value =
                      'screenshots/${file.path.split('/').last}';
                  final relativePath =
                      'screenshots/${file.path.substring(screenshotsDir.path.length + 1)}';
                  await zipEncoder.addFile(file, relativePath);
                  processedFiles++;
                  progress.value = 0.5 +
                      (processedFiles /
                          (totalFiles *
                              2)); // Second half progress for screenshots
                }
              }

              // Complete compression
              await zipEncoder.close();
              Get.back(); // Close progress dialog
              final index = zipFilePath.indexOf("/Android");
              if (index != -1) {
                zipFilePath = zipFilePath.substring(index);
              }
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('备份文件已保存到: $zipFilePath',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('确定'),
                    ),
                  ],
                ),
              );
            } catch (e) {
              Get.back(); // Close progress dialog
              print('压缩文件失败: $e');
              ToastUtil.error('压缩文件失败');
            }
          }),
          _buildMenuItem('联系客服', Icons.headset_mic_outlined, () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B9D89).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.headset_mic,
                        color: Color(0xFF1B9D89),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text('联系客服'),
                  ],
                ),
                content: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B9D89).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '请添加客服微信',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.wechat,
                                  color: Color(0xFF07C160),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'wx123456',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: () {
                                Clipboard.setData(const ClipboardData(
                                  text: 'wx123456',
                                )).then((_) {
                                  ToastUtil.success('复制成功');
                                  Navigator.pop(context);
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1B9D89),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.copy,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      '复制微信号',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      '关闭',
                      style: TextStyle(
                        color: Color(0xFF1B9D89),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          _buildMenuItem('版本号 v1.0.8', Icons.info_outlined, () async {}),
          Obx(() {
            if (userController.isLoggedIn) {
              return _buildMenuItem('退出登录', Icons.exit_to_app, _handleLogout);
            }
            return const SizedBox.shrink();
          }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
