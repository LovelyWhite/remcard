import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/user_controller.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'recharge_view.dart';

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
                          fontSize: 24,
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
                              Get.snackbar(
                                '提示',
                                'ID已复制到剪贴板',
                                snackPosition: SnackPosition.BOTTOM,
                              );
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
          await userController.getUserInfo();
          Get.snackbar(
            '提示',
            '刷新成功',
            snackPosition: SnackPosition.BOTTOM,
          );
        } catch (e) {
          Get.snackbar(
            '提示',
            '刷新失败',
            snackPosition: SnackPosition.BOTTOM,
          );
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
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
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
      await authService.logout();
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
          _buildMenuItem('分享给朋友', Icons.share_outlined, () {}),
          _buildMenuItem('联系客服', Icons.headset_mic_outlined, () {}),
          _buildMenuItem('设置', Icons.settings_outlined, () {}),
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
