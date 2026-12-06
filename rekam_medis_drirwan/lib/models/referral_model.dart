class ReferralModel {
  final String id;
  final String patientId;
  final String medicalRecordId;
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
      'noSuratRujukan': noSuratRujukan,
      'rumahSakitTujuan': rumahSakitTujuan,
      'alasanRujukan': alasanRujukan,
      'statusRujukan': statusRujukan,
      'hasilPemeriksaanBalik': hasilPemeriksaanBalik,
      'tanggalRujukan': tanggalRujukan,
    };
  }
}