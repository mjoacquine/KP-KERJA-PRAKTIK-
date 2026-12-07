import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/referral_model.dart';

class ReferralService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mendapatkan daftar seluruh surat rujukan (Stream real-time)
  Stream<List<ReferralModel>> getReferrals() {
    return _firestore.collection('referrals').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ReferralModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Membuat surat rujukan baru ke Firestore
  Future<void> createReferral(ReferralModel referral) async {
    try {
      await _firestore.collection('referrals').add(referral.toMap());
    } catch (e) {
      throw Exception('Gagal membuat surat rujukan: $e');
    }
  }

  // Memperbarui hasil pemeriksaan balik dari Rumah Sakit & mengubah status rujukan
  Future<void> updateReferralFeedback({
    required String referralId,
    required String hasilBalik,
    required String statusBaru, // Contoh: 'Selesai' atau 'Dalam Perawatan RS'
  }) async {
    try {
      await _firestore.collection('referrals').doc(referralId).update({
        'hasilPemeriksaanBalik': hasilBalik,
        'statusRujukan': statusBaru,
      });
    } catch (e) {
      throw Exception('Gagal memperbarui hasil balik rujukan: $e');
    }
  }

  // Menghapus data rujukan
  Future<void> deleteReferral(String id) async {
    try {
      await _firestore.collection('referrals').doc(id).delete();
    } catch (e) {
      throw Exception('Gagal menghapus rujukan: $e');
    }
  }
}