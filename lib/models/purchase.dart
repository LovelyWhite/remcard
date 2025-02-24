class Purchase {
  final String id;
  final String userId;
  final String membershipId;
  final double price;
  final String orderId;
  final String? alipayTradeNo;
  final String status;
  final DateTime purchaseDate;
  final DateTime expireDate;

  Purchase({
    required this.id,
    required this.userId,
    required this.membershipId,
    required this.price,
    required this.orderId,
    this.alipayTradeNo,
    required this.status,
    required this.purchaseDate,
    required this.expireDate,
  });

  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      id: json['_id'],
      userId: json['userId'],
      membershipId: json['membershipId'],
      price: json['price'].toDouble(),
      orderId: json['orderId'],
      alipayTradeNo: json['alipayTradeNo'],
      status: json['status'],
      purchaseDate: DateTime.parse(json['purchaseDate']),
      expireDate: DateTime.parse(json['expireDate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'membershipId': membershipId,
      'price': price,
      'orderId': orderId,
      'alipayTradeNo': alipayTradeNo,
      'status': status,
      'purchaseDate': purchaseDate.toIso8601String(),
      'expireDate': expireDate.toIso8601String(),
    };
  }
} 