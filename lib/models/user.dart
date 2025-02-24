class User {
  final String id;
  final String username;
  final DateTime? vipExpireDate;

  User({
    required this.id,
    required this.username,
    this.vipExpireDate,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'],
      username: json['username'],
      vipExpireDate: json['vipExpireDate'] != null
          ? DateTime.parse(json['vipExpireDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'vipExpireDate': vipExpireDate?.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? username,
    DateTime? vipExpireDate,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      vipExpireDate: vipExpireDate ?? this.vipExpireDate,
    );
  }
}
