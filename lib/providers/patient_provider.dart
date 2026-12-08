import 'dart:async';

import 'package:flutter/material.dart';

import '../models/patient_model.dart';
import '../services/patient_service.dart';

class PatientProvider with ChangeNotifier {
  final PatientService _patientService = PatientService();

  List<PatientModel> _patients = [];
  List<PatientModel> _allPatients = [];
  StreamSubscription<List<PatientModel>>? _patientsSubscription;
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';

  List<PatientModel> get patients => _patients;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Mendengarkan perubahan data pasien secara real-time dari Firestore
  void fetchPatientsStream() {
    _patientsSubscription?.cancel();
    _isLoading = true;
    _error = null;
    notifyListeners();
    _patientsSubscription = _patientService.getPatients().listen(
      (patientList) {
        _allPatients = patientList;
        _patients = _patientService.filterPatients(_allPatients, _searchQuery);
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Menambah pasien baru
  Future<PatientModel> addPatient(PatientModel newPatient) async {
    try {
      _isLoading = true;
      notifyListeners();

      final savedPatient = await _patientService.addPatient(newPatient);

      _isLoading = false;
      notifyListeners();
      return savedPatient;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updatePatient(String id, PatientModel patient) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _patientService.updatePatient(id, patient);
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
    _searchQuery = query;
    _patients = _patientService.filterPatients(_allPatients, query);
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _patientsSubscription?.cancel();
    super.dispose();
  }
}
