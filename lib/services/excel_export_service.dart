import 'package:excel/excel.dart';

class ExcelExportService {
  // Fungsi untuk menghasilkan dan mengunduh laporan bulanan dalam format Excel
  Future<void> exportMonthlyReportToExcel({
    required String bulanTahun,
    required List<Map<String, dynamic>> dataKunjungan,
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
        'Status Kunjungan',
        'Subjective',
        'Objective / Tanda Vital',
        'Diagnosis (Assessment)',
        'Riwayat Penyakit',
        'Riwayat Penyakit Keluarga',
        'Terapi / Plan',
        'Tindakan Medis',
        'Resep Obat',
        'Edukasi',
        'Dokter Pemeriksa',
      ];

      sheetObject.appendRow(headers.map((h) => TextCellValue(h)).toList());

      // 3. Masukkan Data Kunjungan ke dalam Baris Excel
      for (var item in dataKunjungan) {
        List<CellValue> row = [
          TextCellValue(item['noRm'] ?? '-'),
          TextCellValue(item['namaPasien'] ?? '-'),
          TextCellValue(item['tanggalKunjungan'] ?? '-'),
          TextCellValue(item['statusKunjungan'] ?? '-'),
          TextCellValue(item['subjective'] ?? '-'),
          TextCellValue(item['objective'] ?? '-'),
          TextCellValue(item['assessment'] ?? '-'),
          TextCellValue(item['riwayatPenyakit'] ?? '-'),
          TextCellValue(item['riwayatPenyakitKeluarga'] ?? '-'),
          TextCellValue(item['terapi'] ?? '-'),
          TextCellValue(item['tindakanMedis'] ?? '-'),
          TextCellValue(item['resepObat'] ?? '-'),
          TextCellValue(item['edukasi'] ?? '-'),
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
