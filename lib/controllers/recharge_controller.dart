import 'dart:convert';

import 'package:get/get.dart';
import 'package:rem_card/services/membership_service.dart';
import 'package:rem_card/controllers/user_controller.dart';
import 'package:rem_card/models/membership.dart';
import 'package:rem_card/utils/toast_util.dart';
import 'package:tobias/tobias.dart';
import 'package:fluwx/fluwx.dart';

// 支付方式常量
enum PaymentType {
  alipay,
  wechat,
}

// 全局微信支付回调管理器
class WechatPaymentManager {
  static final WechatPaymentManager _instance = WechatPaymentManager._internal();
  factory WechatPaymentManager() => _instance;
  WechatPaymentManager._internal();
  
  bool _hasInitialized = false;
  
  void init() {
    if (!_hasInitialized) {
      final fluwx = Fluwx();
      fluwx.addSubscriber(_handleWechatResponse);
      _hasInitialized = true;
    }
  }
  
  void _handleWechatResponse(WeChatResponse resp) {
    if (resp is WeChatPaymentResponse) {
      if (resp.errCode == 0) {
        // 支付成功
        Get.back();
        ToastUtil.success('购买成功');
        // 刷新用户信息
        final userController = Get.find<UserController>();
        userController.refreshUserInfo();
      } else if (resp.errCode != -2) { // -2 是用户取消，不显示错误
        ToastUtil.error('支付失败: ${resp.errStr}');
      }
    }
  }
}

class RechargeController extends GetxController {
  final _membershipService = MembershipService();
  final _userController = Get.find<UserController>();
  final _isLoading = false.obs;
  final _membershipPlans = <Membership>[].obs;

  // 默认支付方式
  final Rx<PaymentType> _selectedPaymentType = PaymentType.wechat.obs;

  bool get isLoading => _isLoading.value;
  List<Membership> get membershipPlans => _membershipPlans;
  PaymentType get selectedPaymentType => _selectedPaymentType.value;

  // 设置支付方式
  void setPaymentType(PaymentType type) {
    _selectedPaymentType.value = type;
  }

  @override
  void onInit() {
    super.onInit();
    loadMembershipPlans();
    
    // 初始化微信支付回调管理器
    WechatPaymentManager().init();
  }

  Future<void> loadMembershipPlans() async {
    try {
      _isLoading.value = true;
      final plans = await _membershipService.getMembershipPlans();
      _membershipPlans.value = plans;
    } catch (e) {
      ToastUtil.error('获取会员计划失败');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> handlePurchase(String membershipId) async {
    try {
      _isLoading.value = true;

      // 根据选择的支付方式处理
      if (_selectedPaymentType.value == PaymentType.alipay) {
        await _handleAlipayPurchase(membershipId);
      } else {
        await _handleWechatPurchase(membershipId);
      }
    } catch (e) {
      print(e);
      ToastUtil.error("支付失败");
    } finally {
      _isLoading.value = false;
    }
  }

  // 处理支付宝支付
  Future<void> _handleAlipayPurchase(String membershipId) async {
    // 检查是否安装了支付宝
    final tobias = Tobias();
    final isInstalled = await tobias.isAliPayInstalled;

    if (!isInstalled) {
      ToastUtil.error('请先安装支付宝APP');
      return;
    }

    // 获取支付订单信息
    final result =
        await _membershipService.purchaseMembership(membershipId, 'alipay');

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
      throw Exception(payResult['memo'] ?? '未知错误');
    }
  }

  // 处理微信支付
  Future<void> _handleWechatPurchase(String membershipId) async {
    final fluwx = Fluwx();

    // 检查是否安装了微信
    final isInstalled = await fluwx.isWeChatInstalled;
    if (!isInstalled) {
      ToastUtil.error('请先安装微信APP');
      return;
    }

    // 获取支付订单信息
    final result = await _membershipService.purchaseMembership(
        membershipId, selectedPaymentType.name);

    // 调起微信支付
    final payResult = await fluwx.pay(
        which: Payment(
      appId: result['appid'],
      partnerId: result['partnerid'],
      prepayId: result['prepayid'],
      packageValue: result['package'],
      nonceStr: result['noncestr'],
      timestamp: int.parse(result['timestamp']),
      sign: result['sign'],
    ));

    if (!payResult) {
      throw Exception('调起微信支付失败');
    }
  }
}
