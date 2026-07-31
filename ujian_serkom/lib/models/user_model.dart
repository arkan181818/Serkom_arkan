class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // 'admin' or 'customer'

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'customer',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'customer',
    );
  }

  bool get isAdmin => role.toLowerCase() == 'admin';
}