class PatientModel {
  final String id;
  final String noRm;
  final String namaPasien;
  final String nik;
  final String tanggalLahir;
  final String jenisKelamin;
  final String golonganDarah;
  final String noTelepon;
  final String namaKontakKeluarga;
  final String noTeleponKeluarga;
  final String alamat;
  final String riwayatAlergi;
  final String riwayatPenyakit;

  PatientModel({
    required this.id,
    required this.noRm,
    required this.nik,
    required this.tanggalLahir,
    required this.jenisKelamin,
    required this.golonganDarah,
    required this.noTelepon,
    this.namaKontakKeluarga = '',
    this.noTeleponKeluarga = '',
    required this.alamat,
    required this.riwayatAlergi,
    this.riwayatPenyakit = 'Tidak ada',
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
      namaKontakKeluarga: map['namaKontakKeluarga'] ?? '',
      noTeleponKeluarga: map['noTeleponKeluarga'] ?? '',
      alamat: map['alamat'] ?? '',
      riwayatAlergi: map['riwayatAlergi'] ?? 'Tidak ada',
      riwayatPenyakit: map['riwayatPenyakit'] ?? 'Tidak ada',
    );
  }

  int? get umur {
    final birthDate = DateTime.tryParse(tanggalLahir);
    if (birthDate == null) return null;
    final today = DateTime.now();
    var years = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      years--;
    }
    return years >= 0 ? years : null;
  }

  PatientModel copyWith({String? id, String? noRm}) {
    return PatientModel(
      id: id ?? this.id,
      noRm: noRm ?? this.noRm,
      nik: nik,
      tanggalLahir: tanggalLahir,
      jenisKelamin: jenisKelamin,
      golonganDarah: golonganDarah,
      noTelepon: noTelepon,
      namaKontakKeluarga: namaKontakKeluarga,
      noTeleponKeluarga: noTeleponKeluarga,
      alamat: alamat,
      riwayatAlergi: riwayatAlergi,
      riwayatPenyakit: riwayatPenyakit,
      namaLengkap: namaLengkap,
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
      'namaKontakKeluarga': namaKontakKeluarga,
      'noTeleponKeluarga': noTeleponKeluarga,
      'alamat': alamat,
      'riwayatAlergi': riwayatAlergi,
      'riwayatPenyakit': riwayatPenyakit,
    };
  }
}
