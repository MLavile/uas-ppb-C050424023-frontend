class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? nim;
  final String? phone;
  final String? avatarUrl;
  final bool isActive;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.nim,
    this.phone,
    this.avatarUrl,
    this.isActive = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:        json['id'] ?? 0,
      name:      json['name'] ?? '',
      email:     json['email'] ?? '',
      role:      json['role'] ?? 'mahasiswa',
      nim:       json['nim'],
      phone:     json['phone'],
      avatarUrl: json['avatar_url'] != null ? "${json['avatar_url']}?v=${DateTime.now().millisecondsSinceEpoch}" : null,
      isActive:  json['is_active'] ?? true,
    );
  }

  bool get isAdmin     => role == 'admin';
  bool get isPanitia   => role == 'panitia';
  bool get isMahasiswa => role == 'mahasiswa';
}
