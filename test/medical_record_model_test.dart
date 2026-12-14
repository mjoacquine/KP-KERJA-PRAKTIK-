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
      statusSoap: 'menunggu_dokter',
      perawatUid: 'nurse-1',
      namaPerawat: 'Perawat',
      riwayatAlergi: 'Alergi obat',
      subjective: '',
      objective: '',
      assessment: '',
      plan: '',
      resepObat: const [],
    );

    final restored = MedicalRecordModel.fromMap(record.toMap(), record.id);

    expect(restored.statusSoap, 'menunggu_dokter');
    expect(restored.perawatUid, 'nurse-1');
    expect(restored.namaPerawat, 'Perawat');
    expect(restored.riwayatAlergi, 'Alergi obat');
  });

  test('legacy records default to completed SOAP status', () {
    final record = MedicalRecordModel.fromMap({}, 'record-legacy');

    expect(record.statusSoap, 'selesai');
  });
}
