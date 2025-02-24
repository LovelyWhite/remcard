import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:rem_card/services/membership_service.dart';
import 'package:rem_card/controllers/user_controller.dart';
import 'package:rem_card/models/membership.dart';
import 'package:rem_card/utils/toast_util.dart';
import 'package:tobias/tobias.dart';

class RechargeController extends GetxController {
  final _membershipService = MembershipService();
  final _userController = Get.find<UserController>();
  final _isLoading = false.obs;
  final _membershipPlans = <Membership>[].obs;

  bool get isLoading => _isLoading.value;
  List<Membership> get membershipPlans => _membershipPlans;

  @override
  void onInit() {
    super.onInit();
    loadMembershipPlans();
  }

  Future<void> loadMembershipPlans() async {
    try {
      _isLoading.value = true;
      final plans = await _membershipService.getMembershipPlans();
      _membershipPlans.value = plans;
    } catch (e) {
      ToastUtil.error(e.toString());
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> handlePurchase(String membershipId) async {
    try {
      _isLoading.value = true;

      // 检查是否安装了支付宝
      final tobias = Tobias();
      final isInstalled = await tobias.isAliPayInstalled;

      if (!isInstalled) {
        ToastUtil.error('请先安装支付宝APP');
        return;
      }

      // 获取支付订单信息
      final result = await _membershipService.purchaseMembership(membershipId);

      // 调起支付宝支付
      final payResult = await tobias.pay(result['orderStr']);

      // 处理支付结果
      if (payResult['resultStatus'].toString() == '9000') {
        // 支付成功
        Get.back();
        ToastUtil.success('购买成功');

        // 刷新用户信息
        await _userController.refreshUserInfo();
      } else {
        // 支付失败
        ToastUtil.error(payResult['memo'] ?? '未知错误');
      }
    } catch (e) {
      ToastUtil.error(e.toString());
    } finally {
      _isLoading.value = false;
    }
  }
}
