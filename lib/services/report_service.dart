import 'package:cloud_firestore/cloud_firestore.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> getMonthlyReportSummary(
    String bulanTahun,
  ) async {
    final month = DateTime.tryParse('$bulanTahun-01');
    if (month == null || bulanTahun.length != 7) {
      throw ArgumentError.value(
        bulanTahun,
        'bulanTahun',
        'Format bulan harus YYYY-MM.',
      );
    }

    try {
      final nextMonth = DateTime(month.year, month.month + 1);
      final recordsSnapshot = await _firestore
          .collection('medical_records')
          .get();
      final referralsSnapshot = await _firestore.collection('referrals').get();
      final diagnosisCount = <String, int>{};
      final medicationCount = <String, int>{};
      final treatmentCount = <String, int>{};
      final monthlyPatients = <String>{};
      final interventionRecap = <String, int>{};
      var diagnosticActionCount = 0;
      var interventionCount = 0;
      final details = <Map<String, dynamic>>[];
      final today = DateTime.now();
      var newVisitCount = 0;
      var returningVisitCount = 0;
      var dailyVisitCount = 0;

      for (final document in recordsSnapshot.docs) {
        final data = document.data();
        if (_text(data['statusSoap']) == 'menunggu_dokter') continue;

        final visitDate = _parseDate(data['tanggalKunjungan']);
        if (visitDate != null &&
            visitDate.year == today.year &&
            visitDate.month == today.month &&
            visitDate.day == today.day) {
          dailyVisitCount++;
        }
        if (visitDate == null ||
            visitDate.isBefore(month) ||
            !visitDate.isBefore(nextMonth)) {
          continue;
        }

        final assessment = _text(data['assessment']);
        final icdCode = _text(data['kodeIcd10']);
        final diagnosis = assessment.isEmpty
            ? 'Tidak dicatat'
            : icdCode.isEmpty
            ? assessment
            : '$icdCode - $assessment';
        diagnosisCount.update(
          diagnosis,
          (currentCount) => currentCount + 1,
          ifAbsent: () => 1,
        );
        final visitStatus = _text(data['statusKunjungan']);
        if (visitStatus == 'Baru') newVisitCount++;
        if (visitStatus == 'Lama') returningVisitCount++;

        final treatment = _text(data['tindakanMedis']);
        if (treatment.isNotEmpty) {
          treatmentCount.update(
            treatment,
            (currentCount) => currentCount + 1,
            ifAbsent: () => 1,
          );
        }

        final prescriptions = (data['resepObat'] as List<dynamic>? ?? [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        for (final prescription in prescriptions) {
          final name = _text(prescription['namaObat']);
          if (name.isEmpty) continue;
          final quantity = _quantity(prescription['jumlah']);
          medicationCount.update(
            name,
            (currentCount) => currentCount + quantity,
            ifAbsent: () => quantity,
          );
        }

        final patientKey =
            '${_text(data['noRm'])}|${_text(data['namaPasien'])}';
        monthlyPatients.add(patientKey);

        final planPrognosis = _text(data['plan']);
        if (planPrognosis.isNotEmpty) {
          diagnosticActionCount++;
        }
        if (_hasText(data['tindakanMedis'])) {
          interventionCount++;
          interventionRecap.update(
            treatment,
            (count) => count + 1,
            ifAbsent: () => 1,
          );
        }

        details.add({
          'noRm': _text(data['noRm']),
          'namaPasien': _text(data['namaPasien']),
          'tanggalKunjungan': _text(data['tanggalKunjungan']),
          'statusKunjungan': visitStatus.isEmpty
              ? 'Tidak diketahui'
              : visitStatus,
          'subjective': _text(data['subjective']),
          'objective': _text(data['objective']),
          'assessment': diagnosis,
          'terapi': _text(data['plan']),
          'riwayatPenyakit': _text(data['riwayatPenyakit']),
          'riwayatPenyakitKeluarga': _text(data['riwayatPenyakitKeluarga']),
          'tekananDarah': _text(data['tekananDarah']),
          'suhu': _text(data['suhu']),
          'beratBadan': _text(data['beratBadan']),
          'tinggiBadan': _text(data['tinggiBadan']),
          'edukasi': _text(data['edukasi']),
          'tindakanMedis': treatment,
          'pemeriksaanPenunjang': _text(data['pemeriksaanPenunjang']),
          'resepObat': prescriptions
              .map(
                (item) =>
                    '${_text(item['namaObat'])} (${_text(item['jumlah'])}) '
                    '${_text(item['aturanPakai'])}',
              )
              .join('; '),
          'namaDokter': _text(data['namaDokter']),
        });
      }

      details.sort(
        (first, second) =>
            _text(second['tanggalKunjungan'])
                .compareTo(_text(first['tanggalKunjungan'])),
      );
      final referralCount = referralsSnapshot.docs.where((document) {
        final referralDate = _parseDate(document.data()['tanggalRujukan']);
        return referralDate != null &&
            !referralDate.isBefore(month) &&
            referralDate.isBefore(nextMonth);
      }).length;
      final dailyReferralCount = referralsSnapshot.docs.where((document) {
        final referralDate = _parseDate(document.data()['tanggalRujukan']);
        return referralDate != null &&
            referralDate.year == today.year &&
            referralDate.month == today.month &&
            referralDate.day == today.day;
      }).length;
      final activeReferralCount = referralsSnapshot.docs.where((document) {
        return _text(document.data()['statusRujukan']).toLowerCase() !=
            'selesai';
      }).length;

      return {
        'bulanTahun': bulanTahun,
        'totalKunjungan': details.length,
        'totalPasienBaru': newVisitCount,
        'totalPasienLama': returningVisitCount,
        'totalRujukan': referralCount,
        'kunjunganHariIni': dailyVisitCount,
        'rujukanHariIni': dailyReferralCount,
        'rujukanAktif': activeReferralCount,
        'diagnosisSummary': diagnosisCount,
        'obatSummary': medicationCount,
        'tindakanSummary': treatmentCount,
        'ringkasanBulanan': [
          {
            'bulan': bulanTahun,
            'jumlahPasien': monthlyPatients.length,
            'jumlahTindakanDiagnostik': diagnosticActionCount,
            'rincianTindakanDiagnostik':
                'Interpretasi hasil lab dan foto rontgen',
            'jumlahIntervensi': interventionCount,
            'rincianTindakanIntervensi': _formatRecap(interventionRecap),
          },
        ],
        'detailKunjungan': details,
      };
    } catch (error) {
      throw Exception('Gagal menghasilkan ringkasan laporan: $error');
    }
  }

  DateTime? _parseDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  String _text(Object? value) => value?.toString().trim() ?? '';

  bool _hasText(Object? value) => _text(value).isNotEmpty;

  String _formatRecap(Map<String, int> recap) {
    if (recap.isEmpty) return '---';
    return recap.entries
        .map((entry) => '${entry.key} (${entry.value})')
        .join('; ');
  }

  int _quantity(Object? value) {
    final text = _text(value);
    final numericValue =
        double.tryParse(text) ??
        double.tryParse(RegExp(r'\d+(?:[.,]\d+)?').stringMatch(text) ?? '');
    return numericValue?.round() ?? 1;
  }
}
