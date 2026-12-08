import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<UserModel>> getUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      final users = snapshot.docs
          .map((document) => UserModel.fromMap(document.data(), document.id))
          .toList();
      users.sort(
        (first, second) => first.namaLengkap.toLowerCase().compareTo(
          second.namaLengkap.toLowerCase(),
        ),
      );
      return users;
    });
  }

  Future<void> deleteUserProfile(String uid) async {
    try {
      final userRef = _firestore.collection('users').doc(uid);
      await _firestore.runTransaction((transaction) async {
        final userDocument = await transaction.get(userRef);
        if (!userDocument.exists) {
          throw const UserServiceException('Profil staf tidak ditemukan.');
        }
        if (userDocument.data()?['role'] != 'perawat') {
          throw const UserServiceException(
            'Hanya profil perawat yang dapat dihapus.',
          );
        }
        transaction.delete(userRef);
      });
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        throw const UserServiceException(
          'Akses Firestore ditolak. Periksa Security Rules untuk mengizinkan '
          'dokter menghapus profil staf.',
        );
      }
      throw UserServiceException(
        'Gagal menghapus profil staf dari Firestore: '
        '${error.message ?? error.code}.',
      );
    }
  }

  Future<void> updateNurseProfile({
    required String uid,
    required String namaLengkap,
    required String username,
  }) async {
    final normalizedName = namaLengkap.trim();
    final normalizedUsername = username.trim();
    if (normalizedName.isEmpty || normalizedUsername.isEmpty) {
      throw const UserServiceException(
        'Nama lengkap dan username wajib diisi.',
      );
    }

    try {
      final userRef = _firestore.collection('users').doc(uid);
      await _firestore.runTransaction((transaction) async {
        final userDocument = await transaction.get(userRef);
        if (!userDocument.exists) {
          throw const UserServiceException('Profil perawat tidak ditemukan.');
        }
        if (userDocument.data()?['role'] != 'perawat') {
          throw const UserServiceException(
            'Hanya profil perawat yang dapat diubah.',
          );
        }
        transaction.update(userRef, {
          'namaLengkap': normalizedName,
          'username': normalizedUsername,
        });
      });
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        throw const UserServiceException(
          'Akses Firestore ditolak. Periksa Security Rules untuk mengizinkan '
          'dokter mengubah profil perawat.',
        );
      }
      throw UserServiceException(
        'Gagal memperbarui profil perawat: '
        '${error.message ?? error.code}.',
      );
    }
  }

  Future<UserModel> createStaffAccount({
    required String namaLengkap,
    required String email,
    required String password,
    required String role,
  }) async {
    final normalizedName = namaLengkap.trim();
    final normalizedEmail = email.trim();
    final normalizedRole = role.trim().toLowerCase();
    if (normalizedRole != 'dokter' && normalizedRole != 'perawat') {
      throw const UserServiceException('Role harus dokter atau perawat.');
    }

    FirebaseApp? secondaryApp;
    FirebaseAuth? secondaryAuth;
    User? createdUser;
    var profileSaved = false;
    late final UserModel newUser;

    try {
      secondaryApp = await Firebase.initializeApp(
        name: 'staff-account-${DateTime.now().microsecondsSinceEpoch}',
        options: Firebase.app().options,
      );
      secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      createdUser = credential.user;
      if (createdUser == null) {
        throw const UserServiceException(
          'Firebase tidak mengembalikan akun staf yang baru dibuat.',
        );
      }

      newUser = UserModel(
        uid: createdUser.uid,
        username: normalizedName,
        email: normalizedEmail,
        namaLengkap: normalizedName,
        role: normalizedRole,
      );
      await _firestore
          .collection('users')
          .doc(createdUser.uid)
          .set(newUser.toMap());
      profileSaved = true;
    } catch (error) {
      final cleanupErrors = await _cleanup(
        secondaryApp: secondaryApp,
        secondaryAuth: secondaryAuth,
        createdUser: createdUser,
        rollback: !profileSaved,
      );
      final cleanupMessage = cleanupErrors.isEmpty
          ? ''
          : ' Pembersihan akun sementara juga mengalami kendala: '
                '${cleanupErrors.join('; ')}';

      if (error is FirebaseAuthException) {
        throw UserServiceException(
          '${_authErrorMessage(error)}$cleanupMessage',
        );
      }
      if (error is FirebaseException) {
        final message = error.code == 'permission-denied'
            ? 'Akses Firestore ditolak. Atur Security Rules agar dokter yang '
                  'berwenang dapat membuat profil di users/{uid}.'
            : 'Gagal menyimpan profil staf ke Firestore: '
                  '${error.message ?? error.code}.';
        throw UserServiceException('$message$cleanupMessage');
      }
      if (error is UserServiceException) {
        throw UserServiceException('$error$cleanupMessage');
      }
      throw UserServiceException(
        'Gagal membuat akun staf: $error.$cleanupMessage',
      );
    }

    final cleanupErrors = await _cleanup(
      secondaryApp: secondaryApp,
      secondaryAuth: secondaryAuth,
      rollback: false,
    );
    if (cleanupErrors.isNotEmpty) {
      throw UserServiceException(
        'Akun ${newUser.email} dengan role ${newUser.role} sudah dibuat, '
        'tetapi sesi Firebase sementara gagal ditutup: '
        '${cleanupErrors.join('; ')}',
      );
    }
    return newUser;
  }

  Future<List<Object>> _cleanup({
    required FirebaseApp? secondaryApp,
    required FirebaseAuth? secondaryAuth,
    User? createdUser,
    required bool rollback,
  }) async {
    final errors = <Object>[];
    if (rollback && createdUser != null) {
      try {
        await _firestore.collection('users').doc(createdUser.uid).delete();
      } catch (error) {
        errors.add(error);
      }
      try {
        await createdUser.delete();
      } catch (error) {
        errors.add(error);
      }
    }
    if (secondaryAuth?.currentUser != null) {
      try {
        await secondaryAuth!.signOut();
      } catch (error) {
        errors.add(error);
      }
    }
    if (secondaryApp != null) {
      try {
        await secondaryApp.delete();
      } catch (error) {
        errors.add(error);
      }
    }
    return errors;
  }

  String _authErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Email tersebut sudah terdaftar di Firebase Authentication.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.';
      case 'operation-not-allowed':
        return 'Pendaftaran email dan kata sandi belum diaktifkan di Firebase.';
      case 'network-request-failed':
        return 'Tidak dapat terhubung ke Firebase. Periksa koneksi internet.';
      case 'permission-denied':
        return 'Akun yang sedang login tidak memiliki izin membuat akun staf.';
      default:
        return 'Gagal membuat akun Firebase: ${error.message ?? error.code}.';
    }
  }
}

class UserServiceException implements Exception {
  final String message;

  const UserServiceException(this.message);

  @override
  String toString() => message;
}
