import 'package:flutter/material.dart';
import '../models/medical_record_model.dart';
import '../services/medical_record_service.dart';

class SoapProvider with ChangeNotifier {
  final MedicalRecordService _medicalRecordService = MedicalRecordService();

  bool _isLoading = false;
  List<MedicalRecordModel> _patientHistory = [];

  bool get isLoading => _isLoading;
  List<MedicalRecordModel> get patientHistory => _patientHistory;

  // Menarik riwayat kunjungan medis pasien secara otomatis
  void fetchPatientHistory(String patientId) {
    _medicalRecordService.getPatientMedicalHistory(patientId).listen((historyList) {
      _patientHistory = historyList;
      notifyListeners();
    });
  }

  // Menyimpan data SOAP baru ke database
  Future<void> saveSoapRecord(MedicalRecordModel record) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _medicalRecordService.saveMedicalRecord(record);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Koreksi Rekam Medis (Audit Trail)
  Future<void> correctRecord({
    required String recordId,
    required String catatanKoreksi,
    required String sub,
    required String obj,
    required String ass,
    required String plan,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _medicalRecordService.correctMedicalRecord(
        recordId: recordId,
        catatanKoreksiBaru: catatanKoreksi,
        correctedSubjective: sub,
        correctedObjective: obj,
        correctedAssessment: ass,
        correctedPlan: plan,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}