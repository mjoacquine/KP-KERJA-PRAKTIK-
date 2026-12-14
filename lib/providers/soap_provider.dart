import 'dart:async';
import 'package:flutter/material.dart';
import '../models/medical_record_model.dart';
import '../services/medical_record_service.dart';

class SoapProvider with ChangeNotifier {
  final MedicalRecordService _medicalRecordService = MedicalRecordService();
  bool _isLoading = false;
  List<MedicalRecordModel> _patientHistory = [];
  String? _historyError;
  StreamSubscription<List<MedicalRecordModel>>? _historySubscription;

  bool get isLoading => _isLoading;
  List<MedicalRecordModel> get patientHistory => _patientHistory;
  String? get historyError => _historyError;

  void fetchPatientHistory(String patientId) {
    _historySubscription?.cancel();
    _isLoading = true;
    _historyError = null;
    _patientHistory = [];
    notifyListeners();
    _historySubscription = _medicalRecordService
        .getPatientMedicalHistory(patientId)
        .listen((historyList) {
      _patientHistory = historyList;
      _isLoading = false;
      _historyError = null;
      notifyListeners();
    }, onError: (Object error) {
      _isLoading = false;
      _historyError = error.toString();
      notifyListeners();
    });
  }

  Future<void> saveNurseAssessment(MedicalRecordModel record) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _medicalRecordService.saveNurseAssessment(record);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> saveDoctorAssessment(MedicalRecordModel record) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _medicalRecordService.saveDoctorAssessment(record);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> completeDoctorAssessment({
    required MedicalRecordModel record,
    required String doctorUid,
    required String doctorName,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _medicalRecordService.completeDoctorAssessment(
        record: record,
        doctorUid: doctorUid,
        doctorName: doctorName,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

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

  @override
  void dispose() {
    _historySubscription?.cancel();
    super.dispose();
  }
}