import 'package:flutter/material.dart';

import '../services/report_service.dart';
import '../services/excel_export_service.dart';

class ReportProvider with ChangeNotifier {
  final ReportService _reportService = ReportService();
  final ExcelExportService _excelExportService = ExcelExportService();

  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _currentReportSummary;

  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get currentReportSummary => _currentReportSummary;

  // Mengambil ringkasan laporan bulanan
  Future<void> loadMonthlySummary(String bulanTahun) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _currentReportSummary = await _reportService.getMonthlyReportSummary(
        bulanTahun,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Memproses dan mengunduh laporan ke format Excel
  Future<void> exportReportToExcel({required String bulanTahun}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final summary = _currentReportSummary?['bulanTahun'] == bulanTahun
          ? _currentReportSummary!
          : await _reportService.getMonthlyReportSummary(bulanTahun);
      final details = (summary['detailKunjungan'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
      final monthlySummary = (summary['ringkasanBulanan'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
      await _excelExportService.exportMonthlyReportToExcel(
        bulanTahun: bulanTahun,
        dataRingkasan: monthlySummary,
        dataKunjungan: details,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
