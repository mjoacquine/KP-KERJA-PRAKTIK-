import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/medical_record_model.dart';
import '../providers/soap_provider.dart';
import '../providers/auth_provider.dart';
import '../services/pdf_print_service.dart';
import '../widgets/allergy_alert_banner.dart';
import '../widgets/confirm_dialog.dart';

class SoapFormScreen extends StatefulWidget {
  final String patientId;
  final String patientName;
  final String noRm;
  final int? patientAge;
  final String patientAddress;
  final String riwayatAlergi;
  final String riwayatPenyakit;
  final MedicalRecordModel? draftRecord;
  final VoidCallback? onOpenPatients;

  const SoapFormScreen({
    Key? key,
    required this.patientId,
    required this.patientName,
    required this.noRm,
    this.patientAge,
    this.patientAddress = '',
    required this.riwayatAlergi,
    this.riwayatPenyakit = '',
    this.draftRecord,
    this.onOpenPatients,
  }) : super(key: key);

  @override
  State<SoapFormScreen> createState() => _SoapFormScreenState();
}

class _SoapFormScreenState extends State<SoapFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controller untuk SOAP
  final TextEditingController _subjectiveController = TextEditingController();
  final TextEditingController _objectiveController = TextEditingController();
  final TextEditingController _assessmentController = TextEditingController();
  final TextEditingController _kodeIcd10Controller = TextEditingController();
  final TextEditingController _planController = TextEditingController();
  late final TextEditingController _riwayatPenyakitController;
  final TextEditingController _riwayatKeluargaController =
      TextEditingController();
  final TextEditingController _tekananDarahController = TextEditingController();
  final TextEditingController _suhuController = TextEditingController();
  final TextEditingController _beratBadanController = TextEditingController();
  final TextEditingController _tinggiBadanController = TextEditingController();
  final TextEditingController _denyutNadiController = TextEditingController();
  final TextEditingController _frekuensiNapasController =
      TextEditingController();
  final TextEditingController _pemeriksaanFisikController =
      TextEditingController();
  final TextEditingController _tindakanMedisController =
      TextEditingController();
  final TextEditingController _pemeriksaanPenunjangController =
      TextEditingController();
  final TextEditingController _edukasiController = TextEditingController();
  final TextEditingController _kepatuhanTerapiController =
      TextEditingController();
  final TextEditingController _jumlahHariSakitController =
      TextEditingController();
  final TextEditingController _pekerjaanController = TextEditingController();
  late final TextEditingController _tanggalMulaiSakitController;
  late final TextEditingController _tanggalSelesaiSakitController;

  // List dinamis untuk resep obat (Tipe data generik diperbaiki secara lengkap)
  final List<Map<String, TextEditingController>> _resepList = [];
  bool _needsReferral = false;
  bool _needsSickLeave = false;
  bool _needsHealthCertificate = false;

  @override
  void initState() {
    super.initState();
    _riwayatPenyakitController = TextEditingController(
      text: widget.riwayatPenyakit,
    );
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _tanggalMulaiSakitController = TextEditingController(text: today);
    _tanggalSelesaiSakitController = TextEditingController(text: today);
    final draft = widget.draftRecord;
    if (draft != null) {
      _subjectiveController.text = draft.subjective;
      _objectiveController.text = draft.objective;
      _assessmentController.text = draft.assessment;
      _kodeIcd10Controller.text = draft.kodeIcd10;
      _planController.text = draft.plan;
      _riwayatPenyakitController.text = draft.riwayatPenyakit;
      _riwayatKeluargaController.text = draft.riwayatPenyakitKeluarga;
      _tekananDarahController.text = draft.tekananDarah;
      _suhuController.text = draft.suhu;
      _beratBadanController.text = draft.beratBadan;
      _tinggiBadanController.text = draft.tinggiBadan;
      _denyutNadiController.text = draft.denyutNadi;
      _frekuensiNapasController.text = draft.frekuensiNapas;
      _pemeriksaanFisikController.text = draft.pemeriksaanFisik;
      _tindakanMedisController.text = draft.tindakanMedis;
      _pemeriksaanPenunjangController.text = draft.pemeriksaanPenunjang;
      _edukasiController.text = draft.edukasi;
      _kepatuhanTerapiController.text = draft.kepatuhanTerapi;
      _needsReferral = draft.needsReferral;
      _needsSickLeave = draft.suratSakitDiperlukan;
      _jumlahHariSakitController.text = draft.jumlahHariSakit?.toString() ?? '';
      _tanggalMulaiSakitController.text = draft.tanggalMulaiSakit;
      _tanggalSelesaiSakitController.text = draft.tanggalSelesaiSakit;
      for (final obat in draft.resepObat) {
        _resepList.add({
          'namaObat': TextEditingController(
            text: obat['namaObat']?.toString() ?? '',
          ),
          'jumlah': TextEditingController(
            text: obat['jumlah']?.toString() ?? '',
          ),
          'aturanPakai': TextEditingController(
            text: obat['aturanPakai']?.toString() ?? '',
          ),
        });
      }
    }
    if (widget.patientId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<SoapProvider>(
          context,
          listen: false,
        ).fetchPatientHistory(widget.patientId);
      });
    }
  }

  @override
  void dispose() {
    _subjectiveController.dispose();
    _objectiveController.dispose();
    _assessmentController.dispose();
    _kodeIcd10Controller.dispose();
    _planController.dispose();
    _riwayatPenyakitController.dispose();
    _riwayatKeluargaController.dispose();
    _tekananDarahController.dispose();
    _suhuController.dispose();
    _beratBadanController.dispose();
    _tinggiBadanController.dispose();
    _denyutNadiController.dispose();
    _frekuensiNapasController.dispose();
    _pemeriksaanFisikController.dispose();
    _tindakanMedisController.dispose();
    _pemeriksaanPenunjangController.dispose();
    _edukasiController.dispose();
    _kepatuhanTerapiController.dispose();
    _jumlahHariSakitController.dispose();
    _pekerjaanController.dispose();
    _tanggalMulaiSakitController.dispose();
    _tanggalSelesaiSakitController.dispose();
    for (var item in _resepList) {
      item['namaObat']?.dispose();
      item['jumlah']?.dispose();
      item['aturanPakai']?.dispose();
    }
    super.dispose();
  }

  // Tambah baris input resep obat baru
  void _addResepRow() {
    setState(() {
      _resepList.add({
        'namaObat': TextEditingController(),
        'jumlah': TextEditingController(),
        'aturanPakai': TextEditingController(),
      });
    });
  }

  // Hapus baris resep obat
  void _removeResepRow(int index) {
    setState(() {
      _resepList[index]['namaObat']?.dispose();
      _resepList[index]['jumlah']?.dispose();
      _resepList[index]['aturanPakai']?.dispose();
      _resepList.removeAt(index);
    });
  }

  // Eksekusi Simpan Rekam Medis
  void _submitSoap() {
    if (widget.patientId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih pasien terlebih dahulu dari daftar pasien!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final authUser = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).currentUser;
    if (authUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akun petugas tidak ditemukan. Silakan masuk kembali.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final isDoctor = authUser.role.toLowerCase() == 'dokter';
    if (!isDoctor && widget.draftRecord != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya dokter yang dapat melengkapi kiriman perawat.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      ConfirmDialog.show(
        context: context,
        title: isDoctor
            ? widget.draftRecord == null
                  ? 'Simpan pemeriksaan dokter'
                  : 'Selesaikan SOAP'
            : 'Simpan pemeriksaan perawat',
        message: isDoctor
            ? widget.draftRecord == null
                  ? 'Simpan hasil pemeriksaan dokter untuk ${widget.patientName}?'
                  : 'Lengkapi SOAP untuk pasien ${widget.patientName}?'
            : 'Simpan tanda vital dan riwayat pasien ${widget.patientName} untuk diteruskan ke dokter?',
        confirmText: isDoctor
            ? widget.draftRecord == null
                  ? 'Simpan pemeriksaan'
                  : 'Selesaikan SOAP'
            : 'Kirim ke Dokter',
        onConfirm: () async {
          try {
            final soapProvider = Provider.of<SoapProvider>(
              context,
              listen: false,
            );
            final newRecord = isDoctor
                ? _buildDoctorRecord(authUser.uid, authUser.namaLengkap)
                : _buildNurseRecord(authUser.uid, authUser.namaLengkap);

            if (isDoctor) {
              if (widget.draftRecord == null) {
                await soapProvider.saveDoctorAssessment(newRecord);
              } else {
                await soapProvider.completeDoctorAssessment(
                  record: newRecord,
                  doctorUid: authUser.uid,
                  doctorName: authUser.namaLengkap,
                );
              }
            } else {
              await soapProvider.saveNurseAssessment(newRecord);
            }

            String? certificatePrintError;
            if (isDoctor && newRecord.suratSakitDiperlukan) {
              try {
                await PdfPrintService().printSickLeaveLetter(
                  namaPasien: widget.patientName,
                  umur: widget.patientAge?.toString() ?? '',
                  pekerjaan: _pekerjaanController.text.trim(),
                  alamat: widget.patientAddress,
                  jumlahHari: newRecord.jumlahHariSakit!,
                  tanggalMulai: newRecord.tanggalMulaiSakit,
                  tanggalSelesai: newRecord.tanggalSelesaiSakit,
                  namaDokter: newRecord.namaDokter,
                );
              } catch (error) {
                certificatePrintError = error.toString();
              }
            }
            if (isDoctor && _needsHealthCertificate) {
              try {
                await PdfPrintService().printHealthCertificate(
                  namaPasien: widget.patientName,
                  umur: widget.patientAge?.toString() ?? '',
                  pekerjaan: _pekerjaanController.text.trim(),
                  alamat: widget.patientAddress,
                  namaDokter: newRecord.namaDokter,
                );
              } catch (error) {
                certificatePrintError = error.toString();
              }
            }

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    certificatePrintError == null
                        ? isDoctor
                              ? widget.draftRecord == null
                                    ? 'Pemeriksaan dokter berhasil disimpan.'
                                    : 'SOAP selesai disimpan!'
                              : 'Pemeriksaan perawat terkirim ke antrean dokter.'
                        : 'SOAP tersimpan, tetapi surat keterangan gagal dicetak: '
                              '$certificatePrintError',
                  ),
                  backgroundColor: certificatePrintError == null
                      ? Colors.teal
                      : Colors.orange.shade800,
                ),
              );
              Navigator.pop(context);
            }
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal menyimpan: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
      );
    }
  }

  MedicalRecordModel _buildNurseRecord(String uid, String name) {
    return MedicalRecordModel(
      id: '',
      patientId: widget.patientId,
      noRm: widget.noRm,
      tanggalKunjungan: DateTime.now().toIso8601String(),
      dokterUid: '',
      namaPasien: widget.patientName,
      namaPerawat: name,
      perawatUid: uid,
      riwayatAlergi: widget.riwayatAlergi,
      statusSoap: 'menunggu_dokter',
      subjective: '',
      objective: '',
      assessment: '',
      plan: '',
      resepObat: const [],
      riwayatPenyakit: _riwayatPenyakitController.text.trim(),
      riwayatPenyakitKeluarga: _riwayatKeluargaController.text.trim(),
      tekananDarah: _tekananDarahController.text.trim(),
      suhu: _suhuController.text.trim(),
      beratBadan: _beratBadanController.text.trim(),
      tinggiBadan: _tinggiBadanController.text.trim(),
      denyutNadi: _denyutNadiController.text.trim(),
      frekuensiNapas: _frekuensiNapasController.text.trim(),
    );
  }

  MedicalRecordModel _buildDoctorRecord(String uid, String name) {
    final draft = widget.draftRecord;
    final visitDate =
        draft?.tanggalKunjungan ?? DateTime.now().toIso8601String();
    final resepData = _resepList
        .map((item) {
          return {
            'namaObat': item['namaObat']!.text.trim(),
            'jumlah': item['jumlah']!.text.trim(),
            'aturanPakai': item['aturanPakai']!.text.trim(),
          };
        })
        .where(
          (obat) =>
              obat.values.any((value) => value.toString().trim().isNotEmpty),
        )
        .toList();
    return MedicalRecordModel(
      id: draft?.id ?? '',
      patientId: draft?.patientId ?? widget.patientId,
      noRm: draft?.noRm ?? widget.noRm,
      tanggalKunjungan: visitDate,
      dokterUid: uid,
      namaDokter: name,
      namaPasien: draft?.namaPasien ?? widget.patientName,
      namaPerawat: draft?.namaPerawat ?? '',
      perawatUid: draft?.perawatUid ?? '',
      riwayatAlergi: draft?.riwayatAlergi ?? widget.riwayatAlergi,
      needsReferral: _needsReferral,
      statusKunjungan: draft?.statusKunjungan ?? '',
      statusSoap: 'selesai',
      subjective: _subjectiveController.text.trim(),
      objective: _objectiveController.text.trim(),
      assessment: _assessmentController.text.trim(),
      kodeIcd10: _kodeIcd10Controller.text.trim(),
      plan: _planController.text.trim(),
      resepObat: resepData,
      riwayatPenyakit: _riwayatPenyakitController.text.trim(),
      riwayatPenyakitKeluarga: _riwayatKeluargaController.text.trim(),
      tekananDarah: draft?.tekananDarah ?? _tekananDarahController.text.trim(),
      suhu: draft?.suhu ?? _suhuController.text.trim(),
      beratBadan: draft?.beratBadan ?? _beratBadanController.text.trim(),
      tinggiBadan: draft?.tinggiBadan ?? _tinggiBadanController.text.trim(),
      denyutNadi: draft?.denyutNadi ?? _denyutNadiController.text.trim(),
      frekuensiNapas:
          draft?.frekuensiNapas ?? _frekuensiNapasController.text.trim(),
      pemeriksaanFisik: _pemeriksaanFisikController.text.trim(),
      tindakanMedis: _tindakanMedisController.text.trim(),
      pemeriksaanPenunjang: _pemeriksaanPenunjangController.text.trim(),
      edukasi: _edukasiController.text.trim(),
      kepatuhanTerapi: _kepatuhanTerapiController.text.trim(),
      suratSakitDiperlukan: _needsSickLeave,
      jumlahHariSakit: _needsSickLeave
          ? int.parse(_jumlahHariSakitController.text.trim())
          : null,
      tanggalMulaiSakit: _needsSickLeave
          ? _tanggalMulaiSakitController.text.trim()
          : '',
      tanggalSelesaiSakit: _needsSickLeave
          ? _tanggalSelesaiSakitController.text.trim()
          : '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final soapProvider = Provider.of<SoapProvider>(context);
    final isDoctor =
        Provider.of<AuthProvider>(context).currentUser?.role.toLowerCase() ==
        'dokter';
    final pageTitle = !isDoctor
        ? 'Pemeriksaan perawat'
        : widget.draftRecord == null
        ? 'Pemeriksaan dokter'
        : 'Lengkapi SOAP';
    final patientHistory = soapProvider.patientHistory
        .where((record) => record.id != widget.draftRecord?.id)
        .toList();

    if (widget.patientId.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Pemeriksaan SOAP'),
          backgroundColor: const Color(0xFF0D9488),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.medication_rounded,
                size: 64,
                color: Color(0xFF94A3B8),
              ),
              const SizedBox(height: 16),
              const Text(
                'Silakan pilih pasien terlebih dahulu melalui menu "Manajemen Pasien"\nkemudian klik tombol "Mulai Pemeriksaan SOAP".',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  foregroundColor: Colors.white,
                ),
                onPressed:
                    widget.onOpenPatients ??
                    () {
                      final role = Provider.of<AuthProvider>(
                        context,
                        listen: false,
                      ).currentUser?.role.toLowerCase();
                      Navigator.pushReplacementNamed(
                        context,
                        role == 'dokter'
                            ? '/dashboard-dokter'
                            : '/dashboard-perawat',
                      );
                    },
                child: const Text('Buka Daftar Pasien'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: pageTitle,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ': '),
              TextSpan(
                text: widget.patientName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ' ('),
              TextSpan(
                text: widget.noRm,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ')'),
            ],
          ),
        ),
        backgroundColor: const Color(0xFF0D9488),
        foregroundColor: Colors.white,
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Container(
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Theme(
                data: Theme.of(context).copyWith(
                  inputDecorationTheme: InputDecorationTheme(
                    filled: isDoctor,
                    fillColor: const Color(0xFFFFFBEB),
                  ),
                ),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      _buildWorkflowBanner(isDoctor),
                      if (!isDoctor)
                        ..._buildNurseFields(soapProvider)
                      else ...[
                        const Text(
                          'Formulasi Pemeriksaan Klinis (SOAP)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _subjectiveController,
                          decoration: const InputDecoration(
                            labelText:
                                'S - Subjective (Keluhan Utama & Anamnesis)',
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                          maxLines: 3,
                          validator: (val) =>
                              val!.isEmpty ? 'Subjective wajib diisi' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _objectiveController,
                          decoration: const InputDecoration(
                            labelText: 'O - Objective (Pemeriksaan Fisik & Tanda Vital)',
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                          maxLines: 3,
                          validator: (val) =>
                              val!.isEmpty ? 'Objective wajib diisi' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _assessmentController,
                          decoration: const InputDecoration(
                            labelText: 'A - Assessment (Diagnosis & DD)',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) =>
                              val!.isEmpty ? 'Assessment wajib diisi' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _kodeIcd10Controller,
                          decoration: const InputDecoration(
                            labelText: 'Kode ICD-10 (opsional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _planController,
                          decoration: const InputDecoration(
                            labelText: 'P - Plan / Prognosis (Rencana Terapi, Tindakan & Edukasi)',
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                          maxLines: 2,
                          validator: (val) =>
                              val!.isEmpty ? 'Plan wajib diisi' : null,
                        ),
                        const SizedBox(height: 24),
                        ExpansionTile(
                          initiallyExpanded: true,
                          tilePadding: EdgeInsets.zero,
                          title: const Text(
                            'Riwayat, tanda vital, dan catatan klinis',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          children: [
                            TextFormField(
                              controller: _riwayatPenyakitController,
                              decoration: const InputDecoration(
                                labelText:
                                    'Riwayat penyakit pasien (termasuk bawaan)',
                                border: OutlineInputBorder(),
                                filled: true,
                                fillColor: Color(0xFFFFFBEB),
                              ),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _riwayatKeluargaController,
                              decoration: const InputDecoration(
                                labelText: 'Riwayat penyakit keluarga (termasuk bawaan)',
                                border: OutlineInputBorder(),
                                filled: true,
                                fillColor: Color(0xFFFFFBEB),
                              ),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _buildVitalField(
                                  _tekananDarahController,
                                  'Tekanan darah (mmHg)',
                                  readOnly: widget.draftRecord != null,
                                  isDoctorField: isDoctor,
                                ),
                                _buildVitalField(
                                  _suhuController,
                                  'Suhu (°C)',
                                  readOnly: widget.draftRecord != null,
                                  isDoctorField: isDoctor,
                                ),
                                _buildVitalField(
                                  _beratBadanController,
                                  'Berat badan (kg)',
                                  readOnly: widget.draftRecord != null,
                                  isDoctorField: isDoctor,
                                ),
                                _buildVitalField(
                                  _tinggiBadanController,
                                  'Tinggi badan (cm)',
                                  readOnly: widget.draftRecord != null,
                                  isDoctorField: isDoctor,
                                ),
                                _buildVitalField(
                                  _denyutNadiController,
                                  'Nadi (x/menit)',
                                  readOnly: widget.draftRecord != null,
                                  isDoctorField: isDoctor,
                                ),
                                _buildVitalField(
                                  _frekuensiNapasController,
                                  'Napas (x/menit)',
                                  readOnly: widget.draftRecord != null,
                                  isDoctorField: isDoctor,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _pemeriksaanFisikController,
                              decoration: const InputDecoration(
                                labelText: 'Hasil pemeriksaan fisik',
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _tindakanMedisController,
                              decoration: const InputDecoration(
                                labelText: 'Tindakan medis / injeksi dan dosis',
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _pemeriksaanPenunjangController,
                              decoration: const InputDecoration(
                                labelText: 'Hasil pemeriksaan penunjang',
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _edukasiController,
                              decoration: const InputDecoration(
                                labelText: 'Edukasi / saran',
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _kepatuhanTerapiController,
                              decoration: const InputDecoration(
                                labelText: 'Kepatuhan terapi sebelumnya',
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Pasien membutuhkan rujukan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          subtitle: Text(
                            _needsReferral
                                ? 'SOAP ini akan muncul di halaman Surat Rujukan.'
                                : 'Tidak perlu membuat surat rujukan untuk kunjungan ini.',
                            style: const TextStyle(color: Color(0xFF64748B)),
                          ),
                          value: _needsReferral,
                          activeColor: const Color(0xFF0D9488),
                          onChanged: (value) =>
                              setState(() => _needsReferral = value),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Buat surat keterangan sakit',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          subtitle: const Text(
                            'Jika dipilih, pratinjau cetak akan dibuka setelah SOAP tersimpan.',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                          value: _needsSickLeave,
                          onChanged: (value) =>
                              setState(() => _needsSickLeave = value),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Buat surat keterangan sehat',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          subtitle: const Text(
                            'Jika dipilih, pratinjau cetak akan dibuka setelah SOAP tersimpan.',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                          value: _needsHealthCertificate,
                          onChanged: (value) {
                            setState(() {
                              _needsHealthCertificate = value;
                              if (value) _needsSickLeave = false;
                            });
                          },
                        ),
                        if (_needsSickLeave || _needsHealthCertificate) ...[
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _pekerjaanController,
                            decoration: const InputDecoration(
                              labelText: 'Pekerjaan',
                              hintText: 'Isi pekerjaan secara manual',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (_needsSickLeave) ...[
                          TextFormField(
                            controller: _jumlahHariSakitController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Lama istirahat (hari) *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (!_needsSickLeave) return null;
                              final days = int.tryParse(value?.trim() ?? '');
                              return days == null || days < 1
                                  ? 'Masukkan jumlah hari minimal 1.'
                                  : null;
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildSickLeaveDateField(
                            _tanggalMulaiSakitController,
                            'Tanggal mulai *',
                          ),
                          const SizedBox(height: 12),
                          _buildSickLeaveDateField(
                            _tanggalSelesaiSakitController,
                            'Tanggal selesai *',
                            validator: (value) {
                              if (!_needsSickLeave) return null;
                              final start = DateTime.tryParse(
                                _tanggalMulaiSakitController.text,
                              );
                              final end = DateTime.tryParse(
                                value?.trim() ?? '',
                              );
                              if (start == null || end == null) {
                                return 'Tanggal mulai dan selesai wajib valid.';
                              }
                              if (end.isBefore(start)) {
                                return 'Tanggal selesai tidak boleh sebelum tanggal mulai.';
                              }
                              final days = int.tryParse(
                                _jumlahHariSakitController.text.trim(),
                              );
                              if (days != end.difference(start).inDays + 1) {
                                return 'Rentang tanggal harus sesuai dengan jumlah hari.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Resep obat',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _addResepRow,
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Tambah Obat'),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF0D9488),
                              ),
                            ),
                          ],
                        ),
                        const Text(
                          'Resep tersimpan otomatis di rekam medis saat SOAP diselesaikan.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ..._resepList.asMap().entries.map((entry) {
                          int index = entry.key;
                          var item = entry.value;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: TextFormField(
                                    controller: item['namaObat'],
                                    decoration: const InputDecoration(
                                      labelText: 'Nama Obat & Dosis',
                                      isDense: true,
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextFormField(
                                    controller: item['jumlah'],
                                    decoration: const InputDecoration(
                                      labelText: 'Jumlah',
                                      isDense: true,
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 3,
                                  child: TextFormField(
                                    controller: item['aturanPakai'],
                                    decoration: const InputDecoration(
                                      labelText: 'Aturan Pakai',
                                      isDense: true,
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_rounded,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () => _removeResepRow(index),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        const SizedBox(height: 32),
                        SizedBox(
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: soapProvider.isLoading
                                ? null
                                : _submitSoap,
                            icon: const Icon(
                              Icons.save_rounded,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'LENGKAPI SOAP & SELESAI',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0D9488),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const VerticalDivider(width: 1, color: Color(0xFFE2E8F0)),
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(24),
              color: const Color(0xFFF8FAFC),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Panel Riwayat & Alergi Pasien',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AllergyAlertBanner(riwayatAlergi: widget.riwayatAlergi),
                  const SizedBox(height: 8),
                  const Text(
                    'Riwayat Kunjungan Sebelumnya:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: soapProvider.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF0D9488),
                            ),
                          )
                        : soapProvider.historyError != null
                        ? Center(
                            child: Text(
                              'Gagal memuat riwayat: ${soapProvider.historyError}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.redAccent),
                            ),
                          )
                        : patientHistory.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada riwayat kunjungan terdahulu.',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 13,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: patientHistory.length,
                            itemBuilder: (context, index) {
                              MedicalRecordModel record = patientHistory[index];
                              String formattedDate = record.tanggalKunjungan;
                              try {
                                DateTime dt = DateTime.parse(
                                  record.tanggalKunjungan,
                                );
                                formattedDate = DateFormat(
                                  'dd MMM yyyy',
                                  'id_ID',
                                ).format(dt);
                              } catch (_) {}

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          formattedDate,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            color: Color(0xFF0D9488),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Dx: ${record.assessment}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Terapi: ${record.plan}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                    if (record.riwayatPenyakit.isNotEmpty)
                                      Text(
                                        'Riwayat penyakit: ${record.riwayatPenyakit}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF475569),
                                        ),
                                      ),
                                    if (record.resepObat.isNotEmpty)
                                      Text(
                                        'Resep: ${record.resepObat.map((obat) => '${obat['namaObat'] ?? ''} ${obat['aturanPakai'] ?? ''}').join('; ')}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF475569),
                                        ),
                                      ),
                                    if (record.kepatuhanTerapi.isNotEmpty)
                                      Text(
                                        'Kepatuhan terapi: ${record.kepatuhanTerapi}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF475569),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkflowBanner(bool isDoctor) {
    final isDraft = widget.draftRecord != null;
    final message = isDoctor
        ? isDraft
              ? 'Kiriman perawat oleh ${widget.draftRecord!.namaPerawat.isEmpty ? 'staf perawat' : widget.draftRecord!.namaPerawat}. Tanda vital berwarna hijau dikunci; lengkapi bagian berwarna kuning.'
              : 'Pemeriksaan dimulai langsung oleh dokter. Isi SOAP dan seluruh tanda vital yang diperlukan.'
        : 'Isi riwayat pasien/keluarga dan tanda vital. Dokter akan melengkapi bagian SOAP berikutnya.';
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDoctor ? const Color(0xFFFFF7ED) : const Color(0xFFF0FDFA),
        border: Border.all(
          color: isDoctor ? const Color(0xFFFCD34D) : const Color(0xFF99F6E4),
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isDoctor ? 'TAHAP DOKTER' : 'TAHAP PERAWAT',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDoctor
                  ? const Color(0xFFB45309)
                  : const Color(0xFF0F766E),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildNurseFields(SoapProvider soapProvider) {
    return [
      const Text(
        'Data yang diisi perawat',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E293B),
        ),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _riwayatPenyakitController,
        decoration: const InputDecoration(
          labelText: 'Riwayat penyakit pasien (termasuk bawaan)',
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Color(0xFFF0FDFA),
        ),
        maxLines: 2,
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _riwayatKeluargaController,
        decoration: const InputDecoration(
          labelText: 'Riwayat penyakit keluarga (termasuk bawaan)',
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Color(0xFFF0FDFA),
        ),
        maxLines: 2,
      ),
      const SizedBox(height: 12),
      const Text(
        'Tanda vital',
        style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _buildVitalField(_tekananDarahController, 'Tekanan darah (mmHg)'),
          _buildVitalField(_suhuController, 'Suhu (°C)'),
          _buildVitalField(_beratBadanController, 'Berat badan (kg)'),
          _buildVitalField(_tinggiBadanController, 'Tinggi badan (cm)'),
          _buildVitalField(_denyutNadiController, 'Nadi (x/menit)'),
          _buildVitalField(_frekuensiNapasController, 'Napas (x/menit)'),
        ],
      ),
      const SizedBox(height: 24),
      SizedBox(
        height: 50,
        child: ElevatedButton.icon(
          onPressed: soapProvider.isLoading ? null : _submitSoap,
          icon: const Icon(Icons.send_rounded, color: Colors.white),
          label: const Text(
            'KIRIM PEMERIKSAAN KE DOKTER',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D9488),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildVitalField(
    TextEditingController controller,
    String label, {
    bool readOnly = false,
    bool isDoctorField = false,
  }) {
    return SizedBox(
      width: 180,
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
          filled: true,
          fillColor: readOnly
              ? const Color(0xFFF0FDFA)
              : isDoctorField
              ? const Color(0xFFFFFBEB)
              : const Color(0xFFF0FDFA),
        ),
        readOnly: readOnly,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
    );
  }

  Widget _buildSickLeaveDateField(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: const Icon(Icons.calendar_today_outlined),
      ),
      validator:
          validator ??
          (value) =>
              !_needsSickLeave || DateTime.tryParse(value?.trim() ?? '') != null
              ? null
              : 'Tanggal wajib dipilih.',
      onTap: () async {
        final initialDate =
            DateTime.tryParse(controller.text) ?? DateTime.now();
        final selectedDate = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: DateTime(1900),
          lastDate: DateTime(2100),
        );
        if (selectedDate != null && mounted) {
          controller.text = DateFormat('yyyy-MM-dd').format(selectedDate);
        }
      },
    );
  }
}
