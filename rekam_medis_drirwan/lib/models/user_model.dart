class UserModel {
  final String uid;
  final String username;
  final String email;
  final String namaLengkap;
  final String role; // 'dokter' atau 'perawat'

  UserModel({
    required this.uid,
    this.username = '',
    required this.email,
    required this.namaLengkap,
    required this.role,
  });

  factory UserModel.fromMap(
    Map<String, dynamic> map,
    String uid, {
    String? authEmail,
  }) {
    final rawRole = map['role'];
    if (rawRole is! String) {
      throw const FormatException(
        'Role akun belum diatur pada profil Firestore.',
      );
    }

    final role = rawRole.trim().toLowerCase();
    if (role != 'dokter' && role != 'perawat') {
      throw const FormatException(
        'Role akun harus bernilai "dokter" atau "perawat".',
      );
    }

    final username = map['username'] is String
        ? (map['username'] as String).trim()
        : '';
    final email = map['email'] is String
        ? (map['email'] as String).trim()
        : authEmail ?? '';
    final namaLengkap = map['namaLengkap'] is String
        ? (map['namaLengkap'] as String).trim()
        : username;

    return UserModel(
      uid: uid,
      username: username,
      email: email,
      namaLengkap: namaLengkap,
      role: role,
    );
  }

  // Mengubah objek UserModel ke Map untuk disimpan ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'namaLengkap': namaLengkap,
      'role': role,
    };
  }
}
