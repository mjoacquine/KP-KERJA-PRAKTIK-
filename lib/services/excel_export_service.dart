import 'package:excel/excel.dart';

class ExcelExportService {
  // Fungsi untuk menghasilkan dan mengunduh laporan bulanan dalam format Excel
  Future<void> exportMonthlyReportToExcel({
    required String bulanTahun,
    required List<Map<String, dynamic>> dataKunjungan,
  }) async {
    try {
      final excel = Excel.createExcel();
      final sheetName = 'Laporan_$bulanTahun';
      excel.rename('Sheet1', sheetName);
      final sheetObject = excel[sheetName];
      final headers = [
        'No. RM',
        'Nama Pasien',
        'Tanggal Kunjungan',
        'Status Kunjungan',
        'Keluhan / Anamnesis (S)',
        'Pemeriksaan / Tanda Vital (O)',
        'Diagnosis (A)',
        'Riwayat Penyakit',
        'Riwayat Penyakit Keluarga',
        'Rencana terapi (P)',
        'Tindakan Medis',
        'Resep Obat',
        'Edukasi',
        'Dokter Pemeriksa',
      ];

      sheetObject.appendRow([TextCellValue('LAPORAN REKAM MEDIS')]);
      sheetObject.appendRow([
        TextCellValue('Periode $bulanTahun • ${dataKunjungan.length} kunjungan'),
      ]);
      sheetObject.appendRow([
        TextCellValue(
          'Dibuat ${_formatDate(DateTime.now().toIso8601String())} • '
          'Sumber: data pemeriksaan tersimpan',
        ),
      ]);
      sheetObject.appendRow(headers.map(TextCellValue.new).toList());

      for (final item in dataKunjungan) {
        final row = <CellValue>[
          TextCellValue(_text(item['noRm'])),
          TextCellValue(_text(item['namaPasien'])),
          TextCellValue(_formatDate(_text(item['tanggalKunjungan']))),
          TextCellValue(_text(item['statusKunjungan'])),
          TextCellValue(_text(item['subjective'])),
          TextCellValue(_text(item['objective'])),
          TextCellValue(_text(item['assessment'])),
          TextCellValue(_text(item['riwayatPenyakit'])),
          TextCellValue(_text(item['riwayatPenyakitKeluarga'])),
          TextCellValue(_text(item['terapi'])),
          TextCellValue(_text(item['tindakanMedis'])),
          TextCellValue(_text(item['resepObat'])),
          TextCellValue(_text(item['edukasi'])),
          TextCellValue(_text(item['namaDokter'])),
        ];
        sheetObject.appendRow(row);
      }

      final titleStart = CellIndex.indexByColumnRow(
        columnIndex: 0,
        rowIndex: 0,
      );
      final titleEnd = CellIndex.indexByColumnRow(
        columnIndex: headers.length - 1,
        rowIndex: 0,
      );
      final subtitleStart = CellIndex.indexByColumnRow(
        columnIndex: 0,
        rowIndex: 1,
      );
      final subtitleEnd = CellIndex.indexByColumnRow(
        columnIndex: headers.length - 1,
        rowIndex: 1,
      );
      final metadataStart = CellIndex.indexByColumnRow(
        columnIndex: 0,
        rowIndex: 2,
      );
      final metadataEnd = CellIndex.indexByColumnRow(
        columnIndex: headers.length - 1,
        rowIndex: 2,
      );
      sheetObject.merge(titleStart, titleEnd);
      sheetObject.merge(subtitleStart, subtitleEnd);
      sheetObject.merge(metadataStart, metadataEnd);
      sheetObject.setMergedCellStyle(
        titleStart,
        CellStyle(
          backgroundColorHex: ExcelColor.fromHexString('FF0F172A'),
          fontColorHex: ExcelColor.white,
          fontSize: 18,
          bold: true,
          verticalAlign: VerticalAlign.Center,
        ),
      );
      sheetObject.setMergedCellStyle(
        subtitleStart,
        CellStyle(
          backgroundColorHex: ExcelColor.fromHexString('FFCCFBF1'),
          fontColorHex: ExcelColor.fromHexString('FF115E59'),
          fontSize: 12,
          bold: true,
          verticalAlign: VerticalAlign.Center,
        ),
      );
      sheetObject.setMergedCellStyle(
        metadataStart,
        CellStyle(
          backgroundColorHex: ExcelColor.fromHexString('FFF1F5F9'),
          fontColorHex: ExcelColor.fromHexString('FF475569'),
          fontSize: 10,
          verticalAlign: VerticalAlign.Center,
        ),
      );
      sheetObject.setRowHeight(0, 34);
      sheetObject.setRowHeight(1, 25);
      sheetObject.setRowHeight(2, 22);
      sheetObject.setRowHeight(3, 38);

      final headerStyle = CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('FF0F766E'),
        fontColorHex: ExcelColor.white,
        bold: true,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
        textWrapping: TextWrapping.WrapText,
      );
      final widths = <double>[
        18,
        28,
        22,
        18,
        36,
        36,
        32,
        30,
        30,
        36,
        30,
        42,
        30,
        24,
      ];
      for (var column = 0; column < headers.length; column++) {
        sheetObject.setColumnWidth(column, widths[column]);
        sheetObject
            .cell(
              CellIndex.indexByColumnRow(columnIndex: column, rowIndex: 3),
            )
            .cellStyle = headerStyle;
      }

      for (var row = 0; row < dataKunjungan.length; row++) {
        final isAlternateRow = row.isOdd;
        sheetObject.setRowHeight(row + 4, 48);
        for (var column = 0; column < headers.length; column++) {
          sheetObject
              .cell(
                CellIndex.indexByColumnRow(
                  columnIndex: column,
                  rowIndex: row + 4,
                ),
              )
              .cellStyle = CellStyle(
                backgroundColorHex: ExcelColor.fromHexString(
                  isAlternateRow ? 'FFF8FAFC' : 'FFFFFFFF',
                ),
                fontColorHex: ExcelColor.fromHexString('FF1E293B'),
                verticalAlign: VerticalAlign.Top,
                textWrapping: TextWrapping.WrapText,
              );
        }
      }

      excel.save(fileName: 'Laporan_Rekam_Medis_$bulanTahun.xlsx');
    } catch (e) {
      throw Exception('Gagal mengekspor file Excel: $e');
    }
  }

  String _text(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? '-' : text;
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return _text(value);
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}
