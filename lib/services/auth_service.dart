import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserModel> loginUser(String email, String password) async {
    late final UserCredential credential;
    try {
      credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthServiceException(_authErrorMessage(error));
    }

    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw const AuthServiceException(
        'Firebase tidak mengembalikan akun setelah proses login.',
      );
    }

    try {
      final document = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();
      final data = document.data();
      if (!document.exists || data == null) {
        throw const FormatException(
          'Profil akun belum tersedia di Firestore. Pastikan dokumen users/{uid} '
          'sudah dibuat untuk akun ini.',
        );
      }

      return UserModel.fromMap(
        data,
        document.id,
        authEmail: firebaseUser.email,
      );
    } on FirebaseException catch (error) {
      await _signOutAfterProfileFailure();
      throw AuthServiceException(_profileErrorMessage(error));
    } on FormatException catch (error) {
      await _signOutAfterProfileFailure();
      throw AuthServiceException(error.message);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> _signOutAfterProfileFailure() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthServiceException(
        'Profil tidak dapat dimuat dan sesi login gagal dibersihkan: '
        '${error.message ?? error.code}',
      );
    }
  }

  String _authErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan. Hubungi administrator Fasyankes.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan login. Coba lagi beberapa saat.';
      case 'network-request-failed':
        return 'Tidak dapat terhubung ke Firebase. Periksa koneksi internet.';
      case 'operation-not-allowed':
        return 'Login email dan kata sandi belum diaktifkan di Firebase.';
      default:
        return error.message ?? 'Login Firebase gagal (${error.code}).';
    }
  }

  String _profileErrorMessage(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'Akses profil ditolak. Periksa Firestore Security Rules untuk '
            'mengizinkan pengguna membaca dokumen profilnya.';
      case 'unavailable':
        return 'Firestore tidak dapat dijangkau. Periksa koneksi internet.';
      default:
        return 'Gagal memuat profil pengguna dari Firestore: '
            '${error.message ?? error.code}';
    }
  }
}

class AuthServiceException implements Exception {
  final String message;

  const AuthServiceException(this.message);

  @override
  String toString() => message;
}
