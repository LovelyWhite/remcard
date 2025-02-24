import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rem_card/controllers/recharge_controller.dart';
import 'package:rem_card/models/membership.dart';

class RechargeView extends StatelessWidget {
  const RechargeView({super.key});

  Widget _buildRechargeItem(Membership plan, RechargeController controller) {
    final isRecommended = plan.isRecommended;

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
                        plan.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '¥${plan.price}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isRecommended
                              ? const Color(0xFF1B9D89)
                              : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                Obx(() => InkWell(
                      onTap: controller.isLoading
                          ? null
                          : () => controller.handlePurchase(plan.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isRecommended
                              ? const Color(0xFF1B9D89)
                              : Colors.grey.shade200,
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
                    )),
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
    final controller = Get.put(RechargeController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('会员充值'),
        centerTitle: false,
        backgroundColor: const Color(0xFFF5F5F3),
        elevation: 0,
      ),
      body: Obx(() => controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...controller.membershipPlans
                    .map((plan) => _buildRechargeItem(plan, controller)),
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
            )),
    );
  }
}
