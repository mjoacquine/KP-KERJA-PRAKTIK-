import 'package:cloud_firestore/cloud_firestore.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mengambil ringkasan statistik laporan bulanan berdasarkan rekam medis & rujukan
  Future<Map<String, dynamic>> getMonthlyReportSummary(String bulanTahun) async {
    try {
      // 1. Ambil data rekam medis pada bulan tertentu (Format string tanggal 'YYYY-MM' atau sejenisnya)
      QuerySnapshot medicalSnap = await _firestore
          .collection('medical_records')
          .where('tanggalKunjungan', isGreaterThanOrEqualTo: '$bulanTahun-01')
          .where('tanggalKunjungan', isLessThanOrEqualTo: '$bulanTahun-31')
          .get();

      // 2. Ambil data rujukan pada bulan yang sama
      QuerySnapshot referralSnap = await _firestore
          .collection('referrals')
          .where('tanggalRujukan', isGreaterThanOrEqualTo: '$bulanTahun-01')
          .where('tanggalRujukan', isLessThanOrEqualTo: '$bulanTahun-31')
          .get();

      int totalKunjungan = medicalSnap.docs.length;
      int totalRujukan = referralSnap.docs.length;

      // Agregasi sederhana untuk diagnosis dan obat
      Map<String, int> diagnosisCount = {};
      Map<String, int> obatCount = {};

      for (var doc in medicalSnap.docs) {
        var data = doc.data() as Map<String, dynamic>;
        
        // Rekap Assessment (Diagnosis)
        String assessment = data['assessment'] ?? 'Lain-lain';
        diagnosisCount[assessment] = (diagnosisCount[assessment] ?? 0) + 1;

        // Rekap Penggunaan Obat dari resepObat
        List<dynamic> resep = data['resepObat'] ?? [];
        for (var obat in resep) {
          String namaObat = obat['namaObat'] ?? 'Obat Umum';
          int jumlah = int.tryParse(obat['jumlah']?.toString() ?? '1') ?? 1;
          obatCount[namaObat] = (obatCount[namaObat] ?? 0) + jumlah;
        }
      }

      return {
        'bulanTahun': bulanTahun,
        'totalKunjungan': totalKunjungan,
        'totalRujukan': totalRujukan,
        'diagnosisSummary': diagnosisCount,
        'obatSummary': obatCount,
      };
    } catch (e) {
      throw Exception('Gagal menghasilkan ringkasan laporan: $e');
    }
  }
}