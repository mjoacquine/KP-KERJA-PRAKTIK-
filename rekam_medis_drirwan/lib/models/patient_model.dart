class PatientModel {
  final String id;
  final String noRm;
  final String namaLengkap;
  final String nik;
  final String alamat;
  final String telepon;
  final List<String> riwayatAlergi;
  final String penyakitBawaan;

  PatientModel({
    required this.id,
    required this.noRm,
    required this.namaLengkap,
    required this.nik,
    required this.alamat,
    required this.telepon,
    required this.riwayatAlergi,
    required this.penyakitBawaan,
  });

  factory PatientModel.fromMap(Map<String, dynamic> map, String id) {
    return PatientModel(
      id: id,
      noRm: map['noRm'] ?? '',
      namaLengkap: map['namaLengkap'] ?? '',
      nik: map['nik'] ?? '',
      alamat: map['alamat'] ?? '',
      telepon: map['telepon'] ?? '',
      riwayatAlergi: List<String>.from(map['riwayatAlergi'] ?? []),
      penyakitBawaan: map['penyakitBawaan'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'noRm': noRm,
      'namaLengkap': namaLengkap,
      'nik': nik,
      'alamat': alamat,
      'telepon': telepon,
      'riwayatAlergi': riwayatAlergi,
      'penyakitBawaan': penyakitBawaan,
    };
  }
}