class MedicalRecordModel {
  final String id;
  final String patientId;
  final String noRm;
  final String tanggalKunjungan;
  final String dokterUid;
  
  // SOAP Fields
  final String subjective;
  final String objective;
  final String assessment;
  final String plan;
  
  // Resep Obat & Riwayat Koreksi
  final List<Map<String, dynamic>> resepObat; // Daftar obat, dosis, dan cara pakai
  final String namaDokter;
  final bool isCorrected;
  final String? catatanKoreksi;

  MedicalRecordModel({
    required this.id,
    required this.patientId,
    required this.noRm,
    required this.tanggalKunjungan,
    required this.dokterUid,
    required this.subjective,
    required this.objective,
    required this.assessment,
    required this.plan,
    required this.resepObat,
    this.namaDokter = '',
    this.isCorrected = false,
    this.catatanKoreksi,
  });

  factory MedicalRecordModel.fromMap(Map<String, dynamic> map, String id) {
    return MedicalRecordModel(
      id: id,
      patientId: map['patientId'] ?? '',
      noRm: map['noRm'] ?? '',
      tanggalKunjungan: map['tanggalKunjungan'] ?? '',
      dokterUid: map['dokterUid'] ?? '',
      subjective: map['subjective'] ?? '',
      objective: map['objective'] ?? '',
      assessment: map['assessment'] ?? '',
      plan: map['plan'] ?? '',
      namaDokter: map['namaDokter'] ?? '',
      resepObat: List<Map<String, dynamic>>.from(
        (map['resepObat'] ?? []).map((item) => Map<String, dynamic>.from(item)),
      ),
      isCorrected: map['isCorrected'] ?? false,
      catatanKoreksi: map['catatanKoreksi'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'noRm': noRm,
      'tanggalKunjungan': tanggalKunjungan,
      'dokterUid': dokterUid,
      'subjective': subjective,
      'objective': objective,
      'assessment': assessment,
      'plan': plan,
      'resepObat': resepObat,
      'namaDokter': namaDokter,
      'isCorrected': isCorrected,
      'catatanKoreksi': catatanKoreksi,
    };
  }
}