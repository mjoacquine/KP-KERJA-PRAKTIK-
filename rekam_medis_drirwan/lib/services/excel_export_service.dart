import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';

class ExcelExportService {
  // Fungsi untuk menghasilkan dan mengunduh laporan bulanan dalam format Excel
  Future<void> exportMonthlyReportToExcel({
    required String bulanTahun,
    required List> dataKunjungan,
  }) async {
    try {
      // 1. Buat Workbook Excel baru
      var excel = Excel.createExcel();
      
      // Ubah nama sheet default menjadi 'Laporan Bulanan'
      String sheetName = 'Laporan_$bulanTahun';
      excel.rename('Sheet1', sheetName);
      Sheet sheetObject = excel[sheetName];

      // 2. Buat Header Tabel
      List<String> headers = [
        'No. RM',
        'Nama Pasien',
        'Tanggal Kunjungan',
        'Diagnosis (Assessment)',
        'Terapi / Obat',
        'Dokter Pemeriksa'
      ];
      
      sheetObject.appendRow(headers.map((h) => TextCellValue(h)).toList());

      // 3. Masukkan Data Kunjungan ke dalam Baris Excel
      for (var item in dataKunjungan) {
        List<CellValue> row = [
          TextCellValue(item['noRm'] ?? '-'),
          TextCellValue(item['namaPasien'] ?? '-'),
          TextCellValue(item['tanggalKunjungan'] ?? '-'),
          TextCellValue(item['assessment'] ?? '-'),
          TextCellValue(item['terapi'] ?? '-'),
          TextCellValue(item['namaDokter'] ?? '-'),
        ];
        sheetObject.appendRow(row);
      }

      // 4. Simpan dan unduh file Excel
      excel.save(fileName: 'Laporan_Rekam_Medis_$bulanTahun.xlsx');
      
    } catch (e) {
      throw Exception('Gagal mengekspor file Excel: $e');
    }
  }
}