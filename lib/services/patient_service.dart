import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient_model.dart';

class PatientService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mendapatkan daftar seluruh pasien (Stream real-time)
  Stream<List<PatientModel>> getPatients() {
    return _firestore.collection('patients').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return PatientModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Menambah pasien baru ke Firestore
  Future<void> addPatient(PatientModel patient) async {
    try {
      await _firestore.collection('patients').add(patient.toMap());
    } catch (e) {
      throw Exception('Gagal menambahkan pasien: $e');
    }
  }

  // Mengupdate data pasien
  Future<void> updatePatient(String id, PatientModel patient) async {
    try {
      await _firestore.collection('patients').doc(id).update(patient.toMap());
    } catch (e) {
      throw Exception('Gagal memperbarui data pasien: $e');
    }
  }

  // Menghapus data pasien
  Future<void> deletePatient(String id) async {
    try {
      await _firestore.collection('patients').doc(id).delete();
    } catch (e) {
      throw Exception('Gagal menghapus pasien: $e');
    }
  }

  // Algoritma Pencarian Multi-Parameter (Typo-Tolerant Sederhana)
  // Mencari berdasarkan Nama, No. RM, atau NIK dengan mengabaikan huruf besar/kecil
  Future<List<PatientModel>> searchPatients(String query) async {
    try {
      String formattedQuery = query.toLowerCase().trim();
      
      // Tarik semua data pasien untuk difilter secara fleksibel di sisi klien
      QuerySnapshot snapshot = await _firestore.collection('patients').get();
      
      List<PatientModel> allPatients = snapshot.docs.map((doc) {
        return PatientModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();

      if (formattedQuery.isEmpty) return allPatients;

      // Filter toleran pencarian (nama mengandung kata, atau No. RM / NIK mirip)
      return allPatients.where((patient) {
        final nameMatch = patient.namaLengkap.toLowerCase().contains(formattedQuery);
        final rmMatch = patient.noRm.toLowerCase().contains(formattedQuery);
        final nikMatch = patient.nik.toLowerCase().contains(formattedQuery);
        final addressMatch = patient.alamat.toLowerCase().contains(formattedQuery);

        return nameMatch || rmMatch || nikMatch || addressMatch;
      }).toList();
    } catch (e) {
      throw Exception('Gagal melakukan pencarian pasien: $e');
    }
  }
}