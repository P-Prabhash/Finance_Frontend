class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String currency;
  final bool isActive;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.currency = 'INR',
    this.isActive = true,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      fullName: json['full_name'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      currency: json['currency'] ?? 'INR',
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'currency': currency,
      'is_active': isActive,
      'created_at': createdAt,
    };
  }
}
