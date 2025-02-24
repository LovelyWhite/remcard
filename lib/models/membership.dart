class Membership {
  final String id;
  final String name;
  final int duration;
  final double price;
  final bool isRecommended;

  Membership({
    required this.id,
    required this.name,
    required this.duration,
    required this.price,
    required this.isRecommended,
  });

  factory Membership.fromJson(Map<String, dynamic> json) {
    return Membership(
      id: json['_id'],
      name: json['name'],
      duration: json['duration'],
      price: json['price'].toDouble(),
      isRecommended: json['isRecommended'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'duration': duration,
      'price': price,
      'isRecommended': isRecommended,
    };
  }
} 