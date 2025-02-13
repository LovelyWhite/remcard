import 'package:flutter/material.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  Widget _buildHelpItem(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: const BoxDecoration(
            color: Color(0xFFE5E5E5),
          ),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            content,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildHelpItem(
              '能试用吗',
              '新用户免费试用一天',
            ),
            const SizedBox(height: 16),
            _buildHelpItem(
              '如何使用',
              '只需一步，首页点击【启动】按钮，根据提示操作，直至弹窗出现，回到游戏中，新的一局即开始记牌',
            ),
            const SizedBox(height: 16),
            _buildHelpItem(
              '注意事项',
              '本应用采用录屏识别技术，不能保证百分百正确，也需要自己的判断。尽量保持在游戏界面，尽可能避免聊天、发表情、下拉通知栏，干扰窗口长时间遮挡出牌的区域。以免识别不到、多记，漏记。',
            ),
            const SizedBox(height: 16),
            _buildHelpItem(
              '闪退弹窗消失',
              '需要开启允许在后台运行的权限才行，查看权限管理',
            ),
            const SizedBox(height: 16),
            _buildHelpItem(
              '根本不记或者记的错乱',
              '1.检查是否选择了对应的游戏玩法。\n\n2.手机系统是否开了护眼模式，如果开了需要关闭才行',
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
} 