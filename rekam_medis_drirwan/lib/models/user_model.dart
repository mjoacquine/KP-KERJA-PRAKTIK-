class UserModel {
  final String uid;
  final String username;
  final String email;
  final String role; // 'dokter' atau 'perawat'

  UserModel({
    required this.uid,
    required this.username,
    required this.email,
    required this.role,
  });

  // Mengubah data dari Firestore ke objek UserModel
  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'perawat',
    );
  }

  // Mengubah objek UserModel ke Map untuk disimpan ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'role': role,
    };
  }
}