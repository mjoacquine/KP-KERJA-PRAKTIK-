class MedicalRecordModel {
  final String id;
  final String patientId;
  final String noRm;
  final String tanggalKunjungan;
  final String dokterUid;
  final String namaPasien;
  final bool needsReferral;
  final String statusKunjungan;
  final String statusSoap;
  final String perawatUid;
  final String namaPerawat;
  final String riwayatAlergi;

  // SOAP Fields
  final String subjective;
  final String objective;
  final String assessment;
  final String kodeIcd10;
  final String plan;
  final String riwayatPenyakit;
  final String riwayatPenyakitKeluarga;
  final String tekananDarah;
  final String suhu;
  final String beratBadan;
  final String tinggiBadan;
  final String denyutNadi;
  final String frekuensiNapas;
  final String pemeriksaanFisik;
  final String tindakanMedis;
  final String pemeriksaanPenunjang;
  final String edukasi;
  final String kepatuhanTerapi;
  final bool suratSakitDiperlukan;
  final int? jumlahHariSakit;
  final String tanggalMulaiSakit;
  final String tanggalSelesaiSakit;

  // Resep Obat & Riwayat Koreksi
  final List<Map<String, dynamic>>
  resepObat; // Daftar obat, dosis, dan cara pakai
  final String namaDokter;
  final bool isCorrected;
  final String? catatanKoreksi;

  MedicalRecordModel({
    required this.id,
    required this.patientId,
    required this.noRm,
    required this.tanggalKunjungan,
    required this.dokterUid,
    this.namaPasien = '',
    this.needsReferral = false,
    this.statusKunjungan = '',
    this.statusSoap = 'selesai',
    this.perawatUid = '',
    this.namaPerawat = '',
    this.riwayatAlergi = '',
    required this.subjective,
    required this.objective,
    required this.assessment,
    this.kodeIcd10 = '',
    required this.plan,
    required this.resepObat,
    this.riwayatPenyakit = '',
    this.riwayatPenyakitKeluarga = '',
    this.tekananDarah = '',
    this.suhu = '',
    this.beratBadan = '',
    this.tinggiBadan = '',
    this.denyutNadi = '',
    this.frekuensiNapas = '',
    this.pemeriksaanFisik = '',
    this.tindakanMedis = '',
    this.pemeriksaanPenunjang = '',
    this.edukasi = '',
    this.kepatuhanTerapi = '',
    this.suratSakitDiperlukan = false,
    this.jumlahHariSakit,
    this.tanggalMulaiSakit = '',
    this.tanggalSelesaiSakit = '',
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
      namaPasien: map['namaPasien'] ?? '',
      needsReferral: map['needsReferral'] ?? false,
      statusKunjungan: map['statusKunjungan'] ?? 'Tidak diketahui',
      statusSoap: map['statusSoap'] ?? 'selesai',
      perawatUid: map['perawatUid'] ?? '',
      namaPerawat: map['namaPerawat'] ?? '',
      riwayatAlergi: map['riwayatAlergi'] ?? '',
      subjective: map['subjective'] ?? '',
      objective: map['objective'] ?? '',
      assessment: map['assessment'] ?? '',
      kodeIcd10: map['kodeIcd10'] ?? '',
      plan: map['plan'] ?? '',
      riwayatPenyakit: map['riwayatPenyakit'] ?? '',
      riwayatPenyakitKeluarga: map['riwayatPenyakitKeluarga'] ?? '',
      tekananDarah: map['tekananDarah'] ?? '',
      suhu: map['suhu'] ?? '',
      beratBadan: map['beratBadan'] ?? '',
      tinggiBadan: map['tinggiBadan'] ?? '',
      denyutNadi: map['denyutNadi'] ?? '',
      frekuensiNapas: map['frekuensiNapas'] ?? '',
      pemeriksaanFisik: map['pemeriksaanFisik'] ?? '',
      tindakanMedis: map['tindakanMedis'] ?? '',
      pemeriksaanPenunjang: map['pemeriksaanPenunjang'] ?? '',
      edukasi: map['edukasi'] ?? '',
      kepatuhanTerapi: map['kepatuhanTerapi'] ?? '',
      suratSakitDiperlukan: map['suratSakitDiperlukan'] ?? false,
      jumlahHariSakit: map['jumlahHariSakit'] is num
          ? (map['jumlahHariSakit'] as num).toInt()
          : int.tryParse(map['jumlahHariSakit']?.toString() ?? ''),
      tanggalMulaiSakit: map['tanggalMulaiSakit'] ?? '',
      tanggalSelesaiSakit: map['tanggalSelesaiSakit'] ?? '',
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
      'namaPasien': namaPasien,
      'needsReferral': needsReferral,
      'statusKunjungan': statusKunjungan,
      'statusSoap': statusSoap,
      'perawatUid': perawatUid,
      'namaPerawat': namaPerawat,
      'riwayatAlergi': riwayatAlergi,
      'subjective': subjective,
      'objective': objective,
      'assessment': assessment,
      'kodeIcd10': kodeIcd10,
      'plan': plan,
      'riwayatPenyakit': riwayatPenyakit,
      'riwayatPenyakitKeluarga': riwayatPenyakitKeluarga,
      'tekananDarah': tekananDarah,
      'suhu': suhu,
      'beratBadan': beratBadan,
      'tinggiBadan': tinggiBadan,
      'denyutNadi': denyutNadi,
      'frekuensiNapas': frekuensiNapas,
      'pemeriksaanFisik': pemeriksaanFisik,
      'tindakanMedis': tindakanMedis,
      'pemeriksaanPenunjang': pemeriksaanPenunjang,
      'edukasi': edukasi,
      'kepatuhanTerapi': kepatuhanTerapi,
      'suratSakitDiperlukan': suratSakitDiperlukan,
      'jumlahHariSakit': jumlahHariSakit,
      'tanggalMulaiSakit': tanggalMulaiSakit,
      'tanggalSelesaiSakit': tanggalSelesaiSakit,
      'resepObat': resepObat,
      'namaDokter': namaDokter,
      'isCorrected': isCorrected,
      'catatanKoreksi': catatanKoreksi,
    };
  }
}
