import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/patient_model.dart';

class PatientService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<PatientModel?> getPatientById(String id) async {
    try {
      final document = await _firestore.collection('patients').doc(id).get();
      if (!document.exists || document.data() == null) return null;
      return PatientModel.fromMap(document.data()!, document.id);
    } catch (e) {
      throw Exception('Gagal memuat data pasien: $e');
    }
  }

  // Mendapatkan daftar seluruh pasien (Stream real-time)
  Stream<List<PatientModel>> getPatients() {
    return _firestore.collection('patients').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return PatientModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Menambah pasien baru ke Firestore
  Future<PatientModel> addPatient(PatientModel patient) async {
    try {
      await _ensureUniqueNik(patient.nik);
      final patientRef = _firestore.collection('patients').doc();
      final noRm = 'RM-${DateTime.now().year}-${patientRef.id.toUpperCase()}';
      final savedPatient = patient.copyWith(id: patientRef.id, noRm: noRm);
      await patientRef.set(savedPatient.toMap());
      return savedPatient;
    } catch (e) {
      throw Exception('Gagal menambahkan pasien: $e');
    }
  }

  // Mengupdate data pasien
  Future<void> updatePatient(String id, PatientModel patient) async {
    try {
      await _ensureUniqueNik(patient.nik, exceptId: id);
      await _firestore.collection('patients').doc(id).update(patient.toMap());
    } catch (e) {
      throw Exception('Gagal memperbarui data pasien: $e');
    }
  }

  Future<void> _ensureUniqueNik(String nik, {String? exceptId}) async {
    final normalizedNik = nik.trim();
    if (normalizedNik.isEmpty) return;
    final duplicates = await _firestore
        .collection('patients')
        .where('nik', isEqualTo: normalizedNik)
        .limit(2)
        .get();
    if (duplicates.docs.any((document) => document.id != exceptId)) {
      throw StateError('NIK tersebut sudah terdaftar pada pasien lain.');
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
      return filterPatients(allPatients, formattedQuery);
    } catch (e) {
      throw Exception('Gagal melakukan pencarian pasien: $e');
    }
  }

  List<PatientModel> filterPatients(List<PatientModel> patients, String query) {
    final formattedQuery = query.toLowerCase().trim();
    if (formattedQuery.isEmpty) return patients;
    return patients.where((patient) {
      final searchableValues = [
        patient.namaLengkap,
        patient.noRm,
        patient.nik,
        patient.noTelepon,
        patient.namaKontakKeluarga,
        patient.noTeleponKeluarga,
        patient.alamat,
      ];
      final directMatch = searchableValues.any(
        (value) => value.toLowerCase().contains(formattedQuery),
      );
      final queryTerms = formattedQuery
          .split(RegExp(r'[^a-z0-9]+'))
          .where((term) => term.isNotEmpty)
          .toList();
      final termsMatchAcrossFields = queryTerms.isNotEmpty &&
          queryTerms.every(
            (term) => searchableValues.any(
              (value) => value.toLowerCase().contains(term),
            ),
          );
      return directMatch ||
          termsMatchAcrossFields ||
          _matchesWordsWithTypo(patient.namaLengkap, formattedQuery) ||
          _matchesWordsWithTypo(patient.alamat, formattedQuery);
    }).toList();
  }

  bool _matchesWordsWithTypo(String value, String query) {
    final queryWords = query
        .split(RegExp(r'[^a-z0-9]+'))
        .where((word) => word.isNotEmpty);
    final valueWords = value
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((word) => word.isNotEmpty)
        .toList();
    return queryWords.isNotEmpty &&
        queryWords.every(
          (queryWord) => valueWords.any(
            (valueWord) =>
                valueWord.contains(queryWord) ||
                _editDistanceAtMost(
                  queryWord,
                  valueWord,
                  queryWord.length < 6 ? 1 : 2,
                ),
          ),
        );
  }

  bool _editDistanceAtMost(String first, String second, int maximum) {
    if ((first.length - second.length).abs() > maximum) return false;
    var previous = List<int>.generate(second.length + 1, (index) => index);
    for (var row = 1; row <= first.length; row++) {
      final current = List<int>.filled(second.length + 1, 0);
      current[0] = row;
      var rowMinimum = current[0];
      for (var column = 1; column <= second.length; column++) {
        final substitutionCost =
            first.codeUnitAt(row - 1) == second.codeUnitAt(column - 1) ? 0 : 1;
        current[column] = [
          current[column - 1] + 1,
          previous[column] + 1,
          previous[column - 1] + substitutionCost,
        ].reduce((a, b) => a < b ? a : b);
        if (current[column] < rowMinimum) rowMinimum = current[column];
      }
      if (rowMinimum > maximum) return false;
      previous = current;
    }
    return previous[second.length] <= maximum;
  }
}
