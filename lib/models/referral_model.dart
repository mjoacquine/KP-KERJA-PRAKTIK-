class ReferralModel {
  final String id;
  final String patientId;
  final String medicalRecordId;
  final String noRm;
  final String namaPasien;
  final String diagnosaRujukan;
  final String catatanMedis;
  final String nik;
  final String tanggalLahir;
  final String jenisKelamin;
  final String alamat;
  final String unitTujuan;
  final String dokterTujuan;
  final String namaDokter;
  final String noSuratRujukan;
  final String rumahSakitTujuan;
  final String alasanRujukan;
  final String statusRujukan; // Contoh: 'Dibuat', 'Dirujuk', 'Selesai'
  final String? hasilPemeriksaanBalik;
  final String tanggalRujukan;

  ReferralModel({
    required this.id,
    required this.patientId,
    required this.medicalRecordId,
    this.noRm = '',
    this.namaPasien = '',
    this.diagnosaRujukan = '',
    this.catatanMedis = '',
    this.nik = '',
    this.tanggalLahir = '',
    this.jenisKelamin = '',
    this.alamat = '',
    this.unitTujuan = '',
    this.dokterTujuan = '',
    this.namaDokter = '',
    required this.noSuratRujukan,
    required this.rumahSakitTujuan,
    required this.alasanRujukan,
    required this.statusRujukan,
    this.hasilPemeriksaanBalik,
    required this.tanggalRujukan,
  });

  factory ReferralModel.fromMap(Map<String, dynamic> map, String id) {
    return ReferralModel(
      id: id,
      patientId: map['patientId'] ?? '',
      medicalRecordId: map['medicalRecordId'] ?? '',
      noRm: map['noRm'] ?? '',
      namaPasien: map['namaPasien'] ?? map['namaLengkap'] ?? '',
      diagnosaRujukan:
          map['diagnosaRujukan'] ??
          map['diagnosa'] ??
          map['alasanRujukan'] ??
          '',
      catatanMedis: map['catatanMedis'] ?? '',
      nik: map['nik'] ?? '',
      tanggalLahir: map['tanggalLahir'] ?? '',
      jenisKelamin: map['jenisKelamin'] ?? '',
      alamat: map['alamat'] ?? '',
      unitTujuan: map['unitTujuan'] ?? '',
      dokterTujuan: map['dokterTujuan'] ?? '',
      namaDokter: map['namaDokter'] ?? '',
      noSuratRujukan: map['noSuratRujukan'] ?? '',
      rumahSakitTujuan: map['rumahSakitTujuan'] ?? '',
      alasanRujukan: map['alasanRujukan'] ?? '',
      statusRujukan: map['statusRujukan'] ?? 'Dibuat',
      hasilPemeriksaanBalik: map['hasilPemeriksaanBalik'],
      tanggalRujukan: map['tanggalRujukan'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'medicalRecordId': medicalRecordId,
      'noRm': noRm,
      'namaPasien': namaPasien,
      'diagnosaRujukan': diagnosaRujukan,
      'catatanMedis': catatanMedis,
      'nik': nik,
      'tanggalLahir': tanggalLahir,
      'jenisKelamin': jenisKelamin,
      'alamat': alamat,
      'unitTujuan': unitTujuan,
      'dokterTujuan': dokterTujuan,
      'namaDokter': namaDokter,
      'noSuratRujukan': noSuratRujukan,
      'rumahSakitTujuan': rumahSakitTujuan,
      'alasanRujukan': alasanRujukan,
      'statusRujukan': statusRujukan,
      'hasilPemeriksaanBalik': hasilPemeriksaanBalik,
      'tanggalRujukan': tanggalRujukan,
    };
  }
}
