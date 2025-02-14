import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/membership_service.dart';
import '../controllers/user_controller.dart';

class RechargeView extends StatefulWidget {
  const RechargeView({super.key});

  @override
  State<RechargeView> createState() => _RechargeViewState();
}

class _RechargeViewState extends State<RechargeView> {
  final _membershipService = MembershipService();
  final _userController = Get.find<UserController>();
  bool _isLoading = true;
  List<Map<String, dynamic>> _membershipPlans = [];

  @override
  void initState() {
    super.initState();
    _loadMembershipPlans();
  }

  Future<void> _loadMembershipPlans() async {
    try {
      final plans = await _membershipService.getMembershipPlans();
      setState(() {
        _membershipPlans = plans;
        _isLoading = false;
      });
    } catch (e) {
      Get.snackbar(
        '错误',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handlePurchase(String membershipId) async {
    try {
      setState(() => _isLoading = true);
      final result = await _membershipService.purchaseMembership(membershipId);
      
      // 更新用户信息
      await _userController.setUserInfo({
        'username': _userController.username,
        'id': _userController.userId,
        'vipExpireDate': result['expireDate'],
      });

      Get.back();
      Get.snackbar(
        '成功',
        '购买成功',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        '错误',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildRechargeItem(Map<String, dynamic> plan) {
    final isRecommended = plan['isRecommended'] ?? false;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isRecommended ? const Color(0xFF1B9D89) : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan['name'] ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '¥${plan['price']}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isRecommended ? const Color(0xFF1B9D89) : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: _isLoading ? null : () => _handlePurchase(plan['_id']),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isRecommended ? const Color(0xFF1B9D89) : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '立即购买',
                      style: TextStyle(
                        color: isRecommended ? Colors.white : Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isRecommended)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFF1B9D89),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(8),
                    bottomLeft: Radius.circular(8),
                  ),
                ),
                child: const Text(
                  '推荐',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('会员充值'),
        centerTitle: false,
        backgroundColor: const Color(0xFFF5F5F3),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._membershipPlans.map((plan) => _buildRechargeItem(plan)),
                const SizedBox(height: 16),
                const Text(
                  '充值说明：\n'
                  '1. 充值成功后立即生效\n'
                  '2. 会员有效期从购买日起计算\n'
                  '3. 如遇问题请联系客服',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
              ],
            ),
    );
  }
} 