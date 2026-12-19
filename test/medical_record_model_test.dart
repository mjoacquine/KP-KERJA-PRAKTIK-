import 'package:flutter_test/flutter_test.dart';

import 'package:rekam_medis_drirwan/models/medical_record_model.dart';

void main() {
  test('SOAP workflow and nurse identity survive map serialization', () {
    final record = MedicalRecordModel(
      id: 'record-1',
      patientId: 'patient-1',
      noRm: 'RM-1',
      tanggalKunjungan: '2026-12-14T10:00:00.000',
      dokterUid: '',
      namaPasien: 'Pasien',
      needsReferral: true,
      statusSoap: 'menunggu_dokter',
      perawatUid: 'nurse-1',
      namaPerawat: 'Perawat',
      riwayatAlergi: 'Alergi obat',
      subjective: 'Keluhan pasien',
      objective: 'Pemeriksaan objektif',
      assessment: 'Diagnosis',
      kodeIcd10: 'A00',
      plan: 'Rencana terapi',
      riwayatPenyakit: 'Hipertensi',
      riwayatPenyakitKeluarga: 'Diabetes',
      tekananDarah: '120/80',
      suhu: '36.5',
      beratBadan: '60',
      tinggiBadan: '165',
      denyutNadi: '80',
      frekuensiNapas: '18',
      pemeriksaanFisik: 'Normal',
      tindakanMedis: 'Pemeriksaan',
      pemeriksaanPenunjang: 'Laboratorium',
      edukasi: 'Edukasi pasien',
      kepatuhanTerapi: 'Baik',
      suratSakitDiperlukan: true,
      jumlahHariSakit: 2,
      tanggalMulaiSakit: '2026-12-14',
      tanggalSelesaiSakit: '2026-12-15',
      resepObat: const [
        {
          'namaObat': 'Obat A',
          'jumlah': '10',
          'aturanPakai': '2 kali sehari',
        },
      ],
      namaDokter: 'Dokter',
      isCorrected: true,
      catatanKoreksi: 'Perbaikan catatan',
    );

    final restored = MedicalRecordModel.fromMap(record.toMap(), record.id);

    expect(restored.statusSoap, 'menunggu_dokter');
    expect(restored.perawatUid, 'nurse-1');
    expect(restored.namaPerawat, 'Perawat');
    expect(restored.riwayatAlergi, 'Alergi obat');
    expect(restored.toMap(), record.toMap());
  });

  test('legacy records default to completed SOAP status', () {
    final record = MedicalRecordModel.fromMap({}, 'record-legacy');

    expect(record.statusSoap, 'selesai');
  });
}
