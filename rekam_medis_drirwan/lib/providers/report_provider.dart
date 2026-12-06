import 'package:flutter/material.dart';
import '../services/report_service.dart';
import '../services/excel_export_service.dart';

class ReportProvider with ChangeNotifier {
  final ReportService _reportService = ReportService();
  final ExcelExportService _excelExportService = ExcelExportService();

  bool _isLoading = false;
  Map<String, dynamic>? _currentReportSummary;

  bool get isLoading => _isLoading;
  Map<String, dynamic>? get currentReportSummary => _currentReportSummary;

  // Mengambil ringkasan laporan bulanan
  Future<void> loadMonthlySummary(String bulanTahun) async {
    try {
      _isLoading = true;
      notifyListeners();

      _currentReportSummary = await _reportService.getMonthlyReportSummary(bulanTahun);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Memproses dan mengunduh laporan ke format Excel
  Future<void> exportReportToExcel({
    required String bulanTahun,
    required List<Map<String, dynamic>> detailKunjungan,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _excelExportService.exportMonthlyReportToExcel(
        bulanTahun: bulanTahun,
        dataKunjungan: detailKunjungan,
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