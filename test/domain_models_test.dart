import 'package:flutter_test/flutter_test.dart';

import 'package:rekam_medis_drirwan/models/patient_model.dart';
import 'package:rekam_medis_drirwan/models/referral_model.dart';
import 'package:rekam_medis_drirwan/models/user_model.dart';

void main() {
  group('PatientModel', () {
    test('preserves patient data when serialized to and from a map', () {
      final patient = PatientModel(
        id: 'patient-1',
        noRm: 'RM-2026-001',
        namaLengkap: 'Nama Pasien',
        nik: '1234567890123456',
        tanggalLahir: '1990-05-10',
        jenisKelamin: 'Perempuan',
        golonganDarah: 'A',
        noTelepon: '08123456789',
        namaKontakKeluarga: 'Kontak Keluarga',
        noTeleponKeluarga: '08123456780',
        alamat: 'Jalan Sehat No. 1',
        riwayatAlergi: 'Alergi obat',
        riwayatPenyakit: 'Hipertensi',
      );

      final restored = PatientModel.fromMap(patient.toMap(), patient.id);

      expect(restored.id, patient.id);
      expect(restored.noRm, patient.noRm);
      expect(restored.namaLengkap, patient.namaLengkap);
      expect(restored.nik, patient.nik);
      expect(restored.tanggalLahir, patient.tanggalLahir);
      expect(restored.jenisKelamin, patient.jenisKelamin);
      expect(restored.golonganDarah, patient.golonganDarah);
      expect(restored.noTelepon, patient.noTelepon);
      expect(restored.namaKontakKeluarga, patient.namaKontakKeluarga);
      expect(restored.noTeleponKeluarga, patient.noTeleponKeluarga);
      expect(restored.alamat, patient.alamat);
      expect(restored.riwayatAlergi, patient.riwayatAlergi);
      expect(restored.riwayatPenyakit, patient.riwayatPenyakit);
    });

    test('supports legacy patient names and default values', () {
      final patient = PatientModel.fromMap(
        {'namaPasien': 'Pasien Lama'},
        'patient-legacy',
      );

      expect(patient.namaLengkap, 'Pasien Lama');
      expect(patient.golonganDarah, 'O');
      expect(patient.riwayatAlergi, 'Tidak ada');
      expect(patient.riwayatPenyakit, 'Tidak ada');
    });

    test('copyWith updates identity fields without losing patient data', () {
      final patient = PatientModel(
        id: 'patient-1',
        noRm: 'RM-1',
        namaLengkap: 'Nama Pasien',
        nik: '123',
        tanggalLahir: '1990-05-10',
        jenisKelamin: 'Laki-laki',
        golonganDarah: 'B',
        noTelepon: '0812',
        alamat: 'Alamat',
        riwayatAlergi: 'Tidak ada',
        riwayatPenyakit: 'Asma',
      );

      final updated = patient.copyWith(id: 'patient-2', noRm: 'RM-2');

      expect(updated.id, 'patient-2');
      expect(updated.noRm, 'RM-2');
      expect(updated.namaLengkap, patient.namaLengkap);
      expect(updated.nik, patient.nik);
      expect(updated.riwayatPenyakit, patient.riwayatPenyakit);
    });
  });

  group('ReferralModel', () {
    test('preserves referral and medical-record linkage in map conversion', () {
      final referral = ReferralModel(
        id: 'referral-1',
        patientId: 'patient-1',
        medicalRecordId: 'record-1',
        noRm: 'RM-1',
        namaPasien: 'Nama Pasien',
        diagnosaRujukan: 'Diagnosis',
        catatanMedis: 'Catatan pemeriksaan',
        nik: '1234567890123456',
        tanggalLahir: '1990-05-10',
        jenisKelamin: 'Perempuan',
        alamat: 'Alamat pasien',
        unitTujuan: 'Penyakit Dalam',
        dokterTujuan: 'Dokter Tujuan',
        namaDokter: 'Dokter Pengirim',
        noSuratRujukan: 'REF-001',
        rumahSakitTujuan: 'Rumah Sakit Tujuan',
        alasanRujukan: 'Perlu pemeriksaan lanjutan',
        statusRujukan: 'Dibuat',
        hasilPemeriksaanBalik: 'Catatan balik',
        tanggalRujukan: '2026-12-19',
      );

      final restored = ReferralModel.fromMap(referral.toMap(), referral.id);

      expect(restored.id, referral.id);
      expect(restored.patientId, referral.patientId);
      expect(restored.medicalRecordId, referral.medicalRecordId);
      expect(restored.noRm, referral.noRm);
      expect(restored.namaPasien, referral.namaPasien);
      expect(restored.diagnosaRujukan, referral.diagnosaRujukan);
      expect(restored.catatanMedis, referral.catatanMedis);
      expect(restored.nik, referral.nik);
      expect(restored.tanggalLahir, referral.tanggalLahir);
      expect(restored.jenisKelamin, referral.jenisKelamin);
      expect(restored.alamat, referral.alamat);
      expect(restored.unitTujuan, referral.unitTujuan);
      expect(restored.dokterTujuan, referral.dokterTujuan);
      expect(restored.namaDokter, referral.namaDokter);
      expect(restored.noSuratRujukan, referral.noSuratRujukan);
      expect(restored.rumahSakitTujuan, referral.rumahSakitTujuan);
      expect(restored.alasanRujukan, referral.alasanRujukan);
      expect(restored.statusRujukan, referral.statusRujukan);
      expect(restored.hasilPemeriksaanBalik, referral.hasilPemeriksaanBalik);
      expect(restored.tanggalRujukan, referral.tanggalRujukan);
    });

    test('supports legacy diagnosis fields and default referral status', () {
      final referral = ReferralModel.fromMap(
        {'diagnosa': 'Diagnosis lama', 'namaLengkap': 'Pasien Lama'},
        'referral-legacy',
      );

      expect(referral.diagnosaRujukan, 'Diagnosis lama');
      expect(referral.namaPasien, 'Pasien Lama');
      expect(referral.statusRujukan, 'Dibuat');
    });
  });

  group('UserModel', () {
    test('normalizes valid roles and falls back to the Firebase email', () {
      final user = UserModel.fromMap(
        {
          'username': ' dokter ',
          'namaLengkap': ' Dokter ',
          'role': ' DOKTER ',
        },
        'user-1',
        authEmail: 'dokter@example.com',
      );

      expect(user.uid, 'user-1');
      expect(user.username, 'dokter');
      expect(user.namaLengkap, 'Dokter');
      expect(user.email, 'dokter@example.com');
      expect(user.role, 'dokter');
    });

    test('rejects missing and unsupported roles', () {
      expect(
        () => UserModel.fromMap({}, 'user-1'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => UserModel.fromMap({'role': 'pegawai'}, 'user-1'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
