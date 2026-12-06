import 'package:flutter/material.dart';
import '../models/patient_model.dart';
import '../services/patient_service.dart';

class PatientProvider with ChangeNotifier {
  final PatientService _patientService = PatientService();
  
  List<PatientModel> _patients = [];
  bool _isLoading = false;

  List<PatientModel> get patients => _patients;
  bool get isLoading => _isLoading;

  // Mendengarkan perubahan data pasien secara real-time dari Firestore
  void fetchPatientsStream() {
    _patientService.getPatients().listen((patientList) {
      _patients = patientList;
      notifyListeners();
    });
  }

  // Menambah pasien baru
  Future<void> addPatient(PatientModel newPatient) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _patientService.addPatient(newPatient);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Pencarian Pasien Multi-Parameter (Typo-Tolerant)
  Future<void> searchPatients(String query) async {
    try {
      _isLoading = true;
      notifyListeners();

      _patients = await _patientService.searchPatients(query);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}