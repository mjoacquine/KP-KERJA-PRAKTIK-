import 'dart:async';

import 'package:flutter/material.dart';

import '../models/medical_record_model.dart';
import '../models/referral_model.dart';
import '../services/medical_record_service.dart';
import '../services/patient_service.dart';
import '../services/pdf_print_service.dart';
import '../services/referral_service.dart';

class ReferralListScreen extends StatefulWidget {
  const ReferralListScreen({Key? key}) : super(key: key);

  @override
  State<ReferralListScreen> createState() => _ReferralListScreenState();
}

class _ReferralListScreenState extends State<ReferralListScreen> {
  final ReferralService _referralService = ReferralService();
  final MedicalRecordService _medicalRecordService = MedicalRecordService();
  final PatientService _patientService = PatientService();
  StreamSubscription<List<ReferralModel>>? _referralSubscription;
  StreamSubscription<List<MedicalRecordModel>>? _candidateSubscription;

  bool _isLoading = true;
  String? _referralError;
  String? _candidateError;
  List<ReferralModel> _referralList = [];
  List<MedicalRecordModel> _referralCandidates = [];
  final ScrollController _referralTableScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchReferrals();
  }

  void _fetchReferrals() {
    _referralSubscription = _referralService.getReferrals().listen((data) {
      if (mounted) {
        setState(() {
          _referralList = data;
          _isLoading = false;
          _referralError = null;
        });
      }
    }, onError: (Object error) => _setError(error, isCandidate: false));
    _candidateSubscription = _medicalRecordService
        .getReferralCandidates()
        .listen((data) {
          if (mounted) {
            setState(() {
              _referralCandidates = data;
              _isLoading = false;
              _candidateError = null;
            });
          }
        }, onError: (Object error) => _setError(error, isCandidate: true));
  }

  void _setError(Object error, {required bool isCandidate}) {
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (isCandidate) {
          _candidateError = error.toString();
        } else {
          _referralError = error.toString();
        }
      });
    }
  }

  @override
  void dispose() {
    _referralSubscription?.cancel();
    _candidateSubscription?.cancel();
    _referralTableScrollController.dispose();
    super.dispose();
  }

  Future<void> _createReferral(MedicalRecordModel record) async {
    final draft = await showDialog<_ReferralDraft>(
      context: context,
      builder: (context) => const _ReferralFormDialog(),
    );
    if (draft == null || !mounted) return;

    try {
      final patient = await _patientService.getPatientById(record.patientId);
      if (patient == null) {
        throw StateError(
          'Data pasien tidak ditemukan; surat rujukan tidak dibuat.',
        );
      }
      final now = DateTime.now();
      final medicalNotes = [
        if (record.subjective.isNotEmpty) 'S: ${record.subjective}',
        if (record.objective.isNotEmpty) 'O: ${record.objective}',
        if (record.pemeriksaanFisik.isNotEmpty)
          'Pemeriksaan fisik: ${record.pemeriksaanFisik}',
        if ([
          record.tekananDarah,
          record.suhu,
          record.beratBadan,
          record.tinggiBadan,
        ].any((value) => value.isNotEmpty))
          'Tanda vital: ${record.tekananDarah} mmHg; '
              '${record.suhu} °C; ${record.beratBadan} kg; '
              '${record.tinggiBadan} cm',
        if (record.tindakanMedis.isNotEmpty)
          'Tindakan: ${record.tindakanMedis}',
        if (record.plan.isNotEmpty) 'Rencana: ${record.plan}',
      ].join('\n');
      final referral = ReferralModel(
        id: '',
        patientId: record.patientId,
        medicalRecordId: record.id,
        noRm: patient.noRm,
        namaPasien: patient.namaLengkap,
        diagnosaRujukan: record.assessment,
        catatanMedis: medicalNotes,
        nik: patient.nik,
        tanggalLahir: patient.tanggalLahir,
        jenisKelamin: patient.jenisKelamin,
        alamat: patient.alamat,
        noSuratRujukan: 'RJK-${now.microsecondsSinceEpoch}',
        rumahSakitTujuan: draft.rumahSakitTujuan,
        unitTujuan: draft.unitTujuan,
        dokterTujuan: draft.dokterTujuan,
        namaDokter: record.namaDokter,
        alasanRujukan: draft.alasanRujukan,
        statusRujukan: 'Dibuat',
        tanggalRujukan: now.toIso8601String(),
      );
      await _referralService.createReferralForMedicalRecord(referral);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Surat rujukan berhasil dibuat.'),
            backgroundColor: Colors.teal,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat surat rujukan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showReferralDetails(ReferralModel referral) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detail Surat Rujukan'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRow('No. Surat', referral.noSuratRujukan),
                _detailRow('Nama Pasien', referral.namaPasien),
                _detailRow('No. RM', referral.noRm),
                _detailRow('NIK', referral.nik),
                _detailRow('Tujuan', referral.rumahSakitTujuan),
                _detailRow('Unit tujuan', referral.unitTujuan),
                _detailRow('Dokter tujuan', referral.dokterTujuan),
                _detailRow('Diagnosis', referral.diagnosaRujukan),
                _detailRow('Catatan medis', referral.catatanMedis),
                _detailRow('Alasan', referral.alasanRujukan),
                _detailRow('Tanggal', referral.tanggalRujukan),
              ],
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _editReferralStatus(referral);
            },
            icon: const Icon(Icons.edit_note_rounded),
            label: const Text('Ubah status'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _printReferral(referral);
            },
            icon: const Icon(Icons.print_rounded),
            label: const Text('Cetak Surat'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D9488),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editReferralStatus(ReferralModel referral) async {
    final update = await showDialog<_ReferralUpdate>(
      context: context,
      builder: (context) => _ReferralUpdateDialog(referral: referral),
    );
    if (update == null || !mounted) return;

    try {
      await _referralService.updateReferralFeedback(
        referralId: referral.id,
        hasilBalik: update.hasilPemeriksaanBalik,
        statusBaru: update.status,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Status dan hasil rujukan berhasil diperbarui.'),
            backgroundColor: Colors.teal,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui rujukan: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _printReferral(ReferralModel referral) async {
    try {
      await PdfPrintService().printReferralLetter(
        namaPasien: referral.namaPasien,
        umur: _ageFromBirthDate(referral.tanggalLahir),
        jenisKelamin: referral.jenisKelamin,
        noRm: referral.noRm,
        diagnosisAwal: referral.diagnosaRujukan,
        catatanMedis: referral.catatanMedis,
        rumahSakitTujuan: referral.rumahSakitTujuan,
        namaDokter: referral.namaDokter.isEmpty
            ? 'dr. Irwan'
            : referral.namaDokter,
        noSuratRujukan: referral.noSuratRujukan,
        alasanRujukan: referral.alasanRujukan,
        tanggalRujukan: referral.tanggalRujukan,
        nik: referral.nik,
        alamat: referral.alamat,
        unitTujuan: referral.unitTujuan,
        dokterTujuan: referral.dokterTujuan,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka pratinjau surat rujukan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _ageFromBirthDate(String dateOfBirth) {
    final birthDate = DateTime.tryParse(dateOfBirth);
    if (birthDate == null) return '';
    final today = DateTime.now();
    var age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age >= 0 ? '$age' : '';
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? '-' : value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final createdForRecords = _referralList
        .map((referral) => referral.medicalRecordId)
        .where((id) => id.isNotEmpty)
        .toSet();
    final pendingCandidates = _referralCandidates
        .where((record) => !createdForRecords.contains(record.id))
        .toList();
    final error = _referralError ?? _candidateError;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengelolaan Surat Rujukan Rumah Sakit',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'SOAP yang ditandai membutuhkan rujukan akan muncul di sini untuk dibuatkan surat.',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0D9488)),
                  )
                : error != null
                ? Center(
                    child: Text(
                      'Gagal memuat data rujukan: $error',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  )
                : ListView(
                    children: [
                      const Text(
                        'SOAP yang Membutuhkan Rujukan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (pendingCandidates.isEmpty)
                        _emptyMessage(
                          'Belum ada SOAP yang menunggu surat rujukan.',
                        )
                      else
                        ...pendingCandidates.map(_buildCandidateCard),
                      const SizedBox(height: 24),
                      const Text(
                        'Daftar Surat Rujukan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_referralList.isEmpty)
                        _emptyMessage('Belum ada surat rujukan yang dibuat.')
                      else
                        _buildReferralTable(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _emptyMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
      ),
    );
  }

  Widget _buildCandidateCard(MedicalRecordModel record) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE0F2F1),
          child: Icon(
            Icons.medical_information_outlined,
            color: Color(0xFF0D9488),
          ),
        ),
        title: Text(
          record.namaPasien.isEmpty
              ? 'Pasien ${record.noRm}'
              : record.namaPasien,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'No. RM: ${record.noRm}  •  Diagnosis: ${record.assessment}',
        ),
        trailing: ElevatedButton.icon(
          onPressed: () => _createReferral(record),
          icon: const Icon(Icons.note_add_rounded, size: 18),
          label: const Text('Buat Surat'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D9488),
            foregroundColor: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildReferralTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Scrollbar(
          controller: _referralTableScrollController,
          thumbVisibility: true,
          notificationPredicate: (notification) =>
              notification.metrics.axis == Axis.horizontal,
          child: SingleChildScrollView(
            controller: _referralTableScrollController,
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 900),
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(
                  const Color(0xFFF1F5F9),
                ),
                columns: const [
                  DataColumn(
                    label: Text(
                      'No. RM',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Nama Pasien',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Tanggal Rujukan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Rumah Sakit Tujuan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Diagnosa Rujukan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Status Penanganan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Aksi',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                rows: _referralList.map((referral) {
                  return DataRow(
                    cells: [
                      DataCell(Text(referral.noRm)),
                      DataCell(Text(referral.namaPasien)),
                      DataCell(Text(referral.tanggalRujukan)),
                      DataCell(Text(referral.rumahSakitTujuan)),
                      DataCell(Text(referral.diagnosaRujukan)),
                      DataCell(Text(referral.statusRujukan)),
                      DataCell(
                        IconButton(
                          tooltip: 'Lihat detail surat',
                          icon: const Icon(
                            Icons.visibility,
                            color: Color(0xFF0D9488),
                          ),
                          onPressed: () => _showReferralDetails(referral),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReferralDraft {
  final String rumahSakitTujuan;
  final String unitTujuan;
  final String dokterTujuan;
  final String alasanRujukan;

  const _ReferralDraft({
    required this.rumahSakitTujuan,
    required this.unitTujuan,
    required this.dokterTujuan,
    required this.alasanRujukan,
  });
}

class _ReferralFormDialog extends StatefulWidget {
  const _ReferralFormDialog();

  @override
  State<_ReferralFormDialog> createState() => _ReferralFormDialogState();
}

class _ReferralFormDialogState extends State<_ReferralFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _tujuanController = TextEditingController();
  final _unitController = TextEditingController();
  final _dokterController = TextEditingController();
  final _alasanController = TextEditingController();

  @override
  void dispose() {
    _tujuanController.dispose();
    _unitController.dispose();
    _dokterController.dispose();
    _alasanController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _ReferralDraft(
        rumahSakitTujuan: _tujuanController.text.trim(),
        unitTujuan: _unitController.text.trim(),
        dokterTujuan: _dokterController.text.trim(),
        alasanRujukan: _alasanController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Buat Surat Rujukan'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _tujuanController,
                decoration: const InputDecoration(
                  labelText: 'Rumah sakit / fasilitas tujuan *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Tujuan rujukan wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _unitController,
                decoration: const InputDecoration(
                  labelText: 'Unit / spesialis tujuan (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dokterController,
                decoration: const InputDecoration(
                  labelText: 'Dokter tujuan (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _alasanController,
                decoration: const InputDecoration(
                  labelText: 'Alasan rujukan *',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Alasan rujukan wajib diisi'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D9488),
            foregroundColor: Colors.white,
          ),
          child: const Text('Simpan Surat'),
        ),
      ],
    );
  }
}

class _ReferralUpdate {
  final String status;
  final String hasilPemeriksaanBalik;

  const _ReferralUpdate({
    required this.status,
    required this.hasilPemeriksaanBalik,
  });
}

class _ReferralUpdateDialog extends StatefulWidget {
  final ReferralModel referral;

  const _ReferralUpdateDialog({required this.referral});

  @override
  State<_ReferralUpdateDialog> createState() => _ReferralUpdateDialogState();
}

class _ReferralUpdateDialogState extends State<_ReferralUpdateDialog> {
  late String _status;
  late final TextEditingController _hasilController;

  @override
  void initState() {
    super.initState();
    _status = widget.referral.statusRujukan;
    if (!{'Dibuat', 'Dirujuk', 'Selesai'}.contains(_status)) {
      _status = 'Dibuat';
    }
    _hasilController = TextEditingController(
      text: widget.referral.hasilPemeriksaanBalik ?? '',
    );
  }

  @override
  void dispose() {
    _hasilController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Perbarui Status Rujukan'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Status rujukan',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Dibuat', child: Text('Dibuat')),
                DropdownMenuItem(value: 'Dirujuk', child: Text('Dirujuk')),
                DropdownMenuItem(value: 'Selesai', child: Text('Selesai')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hasilController,
              decoration: const InputDecoration(
                labelText: 'Hasil pemeriksaan balik dari rumah sakit',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(
            context,
            _ReferralUpdate(
              status: _status,
              hasilPemeriksaanBalik: _hasilController.text.trim(),
            ),
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
