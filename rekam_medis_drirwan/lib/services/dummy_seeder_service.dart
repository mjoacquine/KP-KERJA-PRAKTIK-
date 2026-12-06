import 'package:cloud_firestore/cloud_firestore.dart';

class DummySeederService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fungsi utama untuk menyuntikkan data demo/dummy ke Firestore
  Future<void> seedDemoData() async {
    try {
      // 1. Data Dummy Pasien
      List<Map<String, dynamic>> dummyPatients = [
        {
          'noRm': 'RM-2026-001',
          'namaLengkap': 'Budi Santoso',
          'nik': '3201123456780001',
          'tanggalLahir': '1985-05-12',
          'jenisKelamin': 'Laki-laki',
          'alamat': 'Jl. Merdeka No. 45, Bengkulu',
          'noTelepon': '081234567890',
          'riwayatAlergi': 'Alergi obat Amoxicillin',
          'golonganDarah': 'O',
        },
        {
          'noRm': 'RM-2026-002',
          'namaLengkap': 'Siti Aminah',
          'nik': '3201987654320002',
          'tanggalLahir': '1992-08-20',
          'jenisKelamin': 'Perempuan',
          'alamat': 'Jl. Pembangunan No. 12, Bengkulu',
          'noTelepon': '089876543210',
          'riwayatAlergi': 'Tidak ada',
          'golonganDarah': 'A',
        },
        {
          'noRm': 'RM-2026-003',
          'namaLengkap': 'Ahmad Fauzi',
          'nik': '3201112223330003',
          'tanggalLahir': '1978-11-05',
          'jenisKelamin': 'Laki-laki',
          'alamat': 'Jl. Soeprapto No. 88, Bengkulu',
          'noTelepon': '085611223344',
          'riwayatAlergi': 'Alergi Debu & Dingin',
          'golonganDarah': 'B',
        },
      ];

      // Masukkan data pasien dan kumpulkan ID-nya untuk relasi rekam medis
      List<String> insertedPatientIds = [];
      for (var patientData in dummyPatients) {
        // Cek apakah pasien dengan NIK tersebut sudah ada agar tidak duplikat
        var existing = await _firestore
            .collection('patients')
            .where('nik', isEqualTo: patientData['nik'])
            .get();

        if (existing.docs.isEmpty) {
          DocumentReference ref = await _firestore.collection('patients').add(patientData);
          insertedPatientIds.add(ref.id);
        } else {
          insertedPatientIds.add(existing.docs.first.id);
        }
      }

      // 2. Data Dummy Rekam Medis (SOAP)
      if (insertedPatientIds.isNotEmpty) {
        List<Map<String, dynamic>> dummyMedicalRecords = [
          {
            'patientId': insertedPatientIds[0],
            'tanggalKunjungan': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
            'subjective': 'Demam tinggi sejak 2 hari yang lalu, disertai pusing.',
            'objective': 'Suhu: 38.5°C, TD: 120/80 mmHg, Nadi: 88x/menit.',
            'assessment': 'Febris / Common Cold',
            'plan': 'Paracetamol 500mg 3x1, Istirahat cukup.',
            'namaDokter': 'dr. Irwan',
            'resepObat': [
              {'namaObat': 'Paracetamol 500mg', 'jumlah': '10', 'aturanPakai': '3 kali sehari sesudah makan'}
            ],
            'isCorrected': false,
            'catatanKoreksi': '',
          },
          {
            'patientId': insertedPatientIds[1],
            'tanggalKunjungan': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
            'subjective': 'Batuk berdahak dan tenggorokan gatal.',
            'objective': 'Suhu: 36.8°C, TD: 110/70 mmHg, Paru: vesikuler, ada ronchi basah.',
            'assessment': 'Akut Bronkitis / ISPA',
            'plan': 'Ekspektoran, banyak minum air hangat.',
            'namaDokter': 'dr. Irwan',
            'resepObat': [
              {'namaObat': 'Ambroxol Syrup', 'jumlah': '1', 'aturanPakai': '3 kali sehari 1 sendok makan'},
              {'namaObat': 'Glyceryl Guaiacolate', 'jumlah': '15', 'aturanPakai': '3 kali sehari'}
            ],
            'isCorrected': false,
            'catatanKoreksi': '',
          },
        ];

        // Masukkan data rekam medis ke Firestore
        for (var recordData in dummyMedicalRecords) {
          await _firestore.collection('medical_records').add(recordData);
        }
      }

      print('Berhasil menyuntikkan data dummy demo expo ke Firestore!');
    } catch (e) {
      throw Exception('Gagal melakukan seeding data dummy: $e');
    }
  }
}