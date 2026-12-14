import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/medical_record_model.dart';

class MedicalRecordService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Menyimpan pemeriksaan awal perawat sebagai draf untuk dokter.
  Future<void> saveNurseAssessment(MedicalRecordModel record) async {
    try {
      final records = _firestore.collection('medical_records');
      final previousVisits = await records
          .where('patientId', isEqualTo: record.patientId)
          .get();
      if (previousVisits.docs.any(
        (document) =>
            document.data()['statusSoap'] == 'menunggu_dokter',
      )) {
        throw StateError(
          'Pasien ini masih memiliki pemeriksaan yang menunggu dokter.',
        );
      }
      final recordData = record.toMap();
      recordData['statusKunjungan'] = previousVisits.docs.isEmpty
          ? 'Baru'
          : 'Lama';
      recordData['statusSoap'] = 'menunggu_dokter';
      await records.add(recordData);
    } catch (e) {
      throw Exception('Gagal menyimpan rekam medis: $e');
    }
  }

  Future<void> saveDoctorAssessment(MedicalRecordModel record) async {
    try {
      final records = _firestore.collection('medical_records');
      final previousVisits = await records
          .where('patientId', isEqualTo: record.patientId)
          .get();
      if (previousVisits.docs.any(
        (document) =>
            document.data()['statusSoap'] == 'menunggu_dokter',
      )) {
        throw StateError(
          'Pasien ini sudah memiliki pemeriksaan yang menunggu dokter.',
        );
      }
      final recordData = record.toMap();
      recordData['statusKunjungan'] = previousVisits.docs.isEmpty
          ? 'Baru'
          : 'Lama';
      recordData['statusSoap'] = 'selesai';
      await records.add(recordData);
    } catch (e) {
      throw Exception('Gagal menyimpan pemeriksaan dokter: $e');
    }
  }

  Future<void> completeDoctorAssessment({
    required MedicalRecordModel record,
    required String doctorUid,
    required String doctorName,
  }) async {
    try {
      final recordRef = _firestore
          .collection('medical_records')
          .doc(record.id);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(recordRef);
        if (!snapshot.exists ||
            snapshot.data()?['statusSoap'] != 'menunggu_dokter') {
          throw StateError(
            'Pemeriksaan ini tidak lagi menunggu dokter untuk dilengkapi.',
          );
        }
        transaction.update(recordRef, {
          'dokterUid': doctorUid,
          'namaDokter': doctorName,
          'subjective': record.subjective,
          'objective': record.objective,
          'assessment': record.assessment,
          'kodeIcd10': record.kodeIcd10,
          'plan': record.plan,
          'riwayatPenyakit': record.riwayatPenyakit,
          'riwayatPenyakitKeluarga': record.riwayatPenyakitKeluarga,
          'pemeriksaanFisik': record.pemeriksaanFisik,
          'tindakanMedis': record.tindakanMedis,
          'pemeriksaanPenunjang': record.pemeriksaanPenunjang,
          'edukasi': record.edukasi,
          'kepatuhanTerapi': record.kepatuhanTerapi,
          'needsReferral': record.needsReferral,
          'suratSakitDiperlukan': record.suratSakitDiperlukan,
          'jumlahHariSakit': record.jumlahHariSakit,
          'tanggalMulaiSakit': record.tanggalMulaiSakit,
          'tanggalSelesaiSakit': record.tanggalSelesaiSakit,
          'resepObat': record.resepObat,
          'statusSoap': 'selesai',
        });
      });
    } catch (e) {
      throw Exception('Gagal melengkapi rekam medis: $e');
    }
  }

  Stream<List<MedicalRecordModel>> getPendingDoctorAssessments() {
    return _firestore
        .collection('medical_records')
        .where('statusSoap', isEqualTo: 'menunggu_dokter')
        .snapshots()
        .map((snapshot) {
          final records = snapshot.docs
              .map((doc) => MedicalRecordModel.fromMap(doc.data(), doc.id))
              .toList();
          records.sort(
            (a, b) => a.tanggalKunjungan.compareTo(b.tanggalKunjungan),
          );
          return records;
        });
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
