import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/medical_record_model.dart';

class MedicalRecordService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Menyimpan data SOAP baru & resep obat
  Future<void> saveMedicalRecord(MedicalRecordModel record) async {
    try {
      final records = _firestore.collection('medical_records');
      final previousVisits = await records
          .where('patientId', isEqualTo: record.patientId)
          .limit(1)
          .get();
      final recordData = record.toMap();
      recordData['statusKunjungan'] = previousVisits.docs.isEmpty
          ? 'Baru'
          : 'Lama';
      await records.add(recordData);
    } catch (e) {
      throw Exception('Gagal menyimpan rekam medis: $e');
    }
  }

  // Menarik riwayat kunjungan medis pasien secara otomatis berdasarkan patientId
  Stream<List<MedicalRecordModel>> getPatientMedicalHistory(String patientId) {
    return _firestore
        .collection('medical_records')
        .where('patientId', isEqualTo: patientId)
        .snapshots()
        .map((snapshot) {
          final records = snapshot.docs.map((doc) {
            return MedicalRecordModel.fromMap(doc.data(), doc.id);
          }).toList();
          records.sort(
            (a, b) => b.tanggalKunjungan.compareTo(a.tanggalKunjungan),
          );
          return records;
        });
  }

  Stream<List<MedicalRecordModel>> getReferralCandidates() {
    return _firestore
        .collection('medical_records')
        .where('needsReferral', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final records = snapshot.docs.map((doc) {
            return MedicalRecordModel.fromMap(doc.data(), doc.id);
          }).toList();
          records.sort(
            (a, b) => b.tanggalKunjungan.compareTo(a.tanggalKunjungan),
          );
          return records;
        });
  }

  // Prosedur Koreksi Rekam Medis (Audit Trail tanpa menghapus data asli)
  Future<void> correctMedicalRecord({
    required String recordId,
    required String catatanKoreksiBaru,
    required String correctedSubjective,
    required String correctedObjective,
    required String correctedAssessment,
    required String correctedPlan,
  }) async {
    try {
      await _firestore.collection('medical_records').doc(recordId).update({
        'subjective': correctedSubjective,
        'objective': correctedObjective,
        'assessment': correctedAssessment,
        'plan': correctedPlan,
        'isCorrected': true,
        'catatanKoreksi': catatanKoreksiBaru,
      });
    } catch (e) {
      throw Exception('Gagal melakukan koreksi rekam medis: $e');
    }
  }
}
