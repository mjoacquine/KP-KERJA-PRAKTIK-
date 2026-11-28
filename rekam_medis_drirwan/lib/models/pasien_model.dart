class PasienModel {
  final String noRekamMedis;
  final String namaPasien;
  final String nik;
  final int umur;
  final String jenisKelamin;
  final String alamat;
  final String noTelepon;
  final String riwayatAlergi;
  final String penyakitBawaan;
  final String statusKunjungan;

  const PasienModel({
    required this.noRekamMedis,
    required this.namaPasien,
    required this.nik,
    required this.umur,
    required this.jenisKelamin,
    required this.alamat,
    required this.noTelepon,
    required this.riwayatAlergi,
    required this.penyakitBawaan,
    required this.statusKunjungan,
  });
}