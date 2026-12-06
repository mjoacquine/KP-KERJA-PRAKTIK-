class PatientModel {
  final String id;
  final String noRm;
  final String namaPasien;
  final String nik;
  final String tanggalLahir;
  final String jenisKelamin;
  final String golonganDarah;
  final String noTelepon;
  final String alamat;
  final String riwayatAlergi;

  PatientModel({
    required this.id,
    required this.noRm,
    required this.nik,
    required this.tanggalLahir,
    required this.jenisKelamin,
    required this.golonganDarah,
    required this.noTelepon,
    required this.alamat,
    required this.riwayatAlergi,
    required String namaLengkap,
    String? namaPasien,
  }) : namaPasien = namaPasien ?? namaLengkap;

  String get namaLengkap => namaPasien;

  // Membuat objek PatientModel dari data Map Firestore
  factory PatientModel.fromMap(Map<String, dynamic> map, String id) {
    return PatientModel(
      id: id,
      noRm: map['noRm'] ?? '',
      namaLengkap: map['namaLengkap'] ?? map['namaPasien'] ?? '',
      nik: map['nik'] ?? '',
      tanggalLahir: map['tanggalLahir'] ?? '',
      jenisKelamin: map['jenisKelamin'] ?? '',
      golonganDarah: map['golonganDarah'] ?? 'O',
      noTelepon: map['noTelepon'] ?? '',
      alamat: map['alamat'] ?? '',
      riwayatAlergi: map['riwayatAlergi'] ?? 'Tidak ada',
    );
  }

  // Mengubah objek PatientModel menjadi Map untuk disimpan ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'noRm': noRm,
      'namaPasien': namaPasien,
      'namaLengkap': namaPasien,
      'nik': nik,
      'tanggalLahir': tanggalLahir,
      'jenisKelamin': jenisKelamin,
      'golonganDarah': golonganDarah,
      'noTelepon': noTelepon,
      'alamat': alamat,
      'riwayatAlergi': riwayatAlergi,
    };
  }
}