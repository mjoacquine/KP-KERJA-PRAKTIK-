import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/medical_record_model.dart';
import '../models/patient_model.dart';
import '../providers/auth_provider.dart';
import '../services/medical_record_service.dart';
import '../services/patient_service.dart';
import 'soap_form_screen.dart';

class SoapPatientSelectionScreen extends StatefulWidget {
  final VoidCallback? onOpenPatients;

  const SoapPatientSelectionScreen({super.key, this.onOpenPatients});

  @override
  State<SoapPatientSelectionScreen> createState() =>
      _SoapPatientSelectionScreenState();
}

class _SoapPatientSelectionScreenState
    extends State<SoapPatientSelectionScreen> {
  final PatientService _patientService = PatientService();
  final MedicalRecordService _medicalRecordService = MedicalRecordService();
  final TextEditingController _searchController = TextEditingController();
  late Stream<List<PatientModel>> _patientsStream;
  late Stream<List<MedicalRecordModel>> _pendingAssessmentsStream;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _patientsStream = _patientService.getPatients();
    _pendingAssessmentsStream = _medicalRecordService
        .getPendingDoctorAssessments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reloadPatients() {
    setState(() => _patientsStream = _patientService.getPatients());
  }

  void _reloadPendingAssessments() {
    setState(
      () => _pendingAssessmentsStream = _medicalRecordService
          .getPendingDoctorAssessments(),
    );
  }

  void _openSoap(PatientModel patient, {MedicalRecordModel? draftRecord}) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => SoapFormScreen(
          patientId: patient.id,
          patientName: patient.namaLengkap,
          noRm: patient.noRm,
          patientAge: patient.umur,
          patientAddress: patient.alamat,
          riwayatAlergi: patient.riwayatAlergi,
          riwayatPenyakit: patient.riwayatPenyakit,
          draftRecord: draftRecord,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDoctor =
        context.watch<AuthProvider>().currentUser?.role.toLowerCase() ==
        'dokter';
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isDoctor ? 'Daftar pasien untuk pemeriksaan' : 'Pilih pasien',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isDoctor
                ? 'Pasien dengan kiriman perawat ditandai untuk dilanjutkan. Dokter juga dapat memulai pemeriksaan langsung.'
                : 'Pilih pasien untuk mulai mencatat riwayat dan tanda vital.',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: isDoctor
                  ? 'Cari nama, No. RM, NIK, telepon, kontak keluarga, atau alamat'
                  : 'Cari nama, No. RM, NIK, telepon, kontak keluarga, atau alamat',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF0D9488),
              ),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: isDoctor
                ? _buildDoctorPatientList()
                : _buildPatientList(isDoctor: false),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorPatientList() {
    return StreamBuilder<List<MedicalRecordModel>>(
      stream: _pendingAssessmentsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _messageState(
            icon: Icons.cloud_off_rounded,
            message:
                'Status pemeriksaan perawat gagal dimuat: ${snapshot.error}',
            actionLabel: 'Coba lagi',
            onAction: _reloadPendingAssessments,
          );
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF0D9488)),
          );
        }
        return _buildPatientList(
          isDoctor: true,
          pendingRecords: snapshot.data!,
        );
      },
    );
  }

  Widget _buildPatientList({
    required bool isDoctor,
    List<MedicalRecordModel> pendingRecords = const [],
  }) {
    final pendingByPatient = <String, MedicalRecordModel>{
      for (final record in pendingRecords) record.patientId: record,
    };
    return StreamBuilder<List<PatientModel>>(
      stream: _patientsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _messageState(
            icon: Icons.cloud_off_rounded,
            message: 'Data pasien gagal dimuat: ${snapshot.error}',
            actionLabel: 'Coba lagi',
            onAction: _reloadPatients,
          );
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF0D9488)),
          );
        }
        final allPatients = snapshot.data!;
        final patients = _patientService.filterPatients(allPatients, _query);
        if (patients.isEmpty) {
          final noPatients = allPatients.isEmpty;
          return _messageState(
            icon: noPatients
                ? Icons.person_add_alt_1_rounded
                : Icons.search_off_rounded,
            message: noPatients
                ? 'Belum ada pasien terdaftar. Tambahkan pasien melalui menu Data Pasien.'
                : 'Tidak ada pasien yang cocok. Coba kata kunci lain.',
            actionLabel: noPatients ? 'Buka Data Pasien' : null,
            onAction: noPatients ? widget.onOpenPatients : null,
          );
        }
        return ListView.separated(
          itemCount: patients.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final patient = patients[index];
            return _buildPatientCard(
              patient,
              isDoctor: isDoctor,
              pendingRecord: pendingByPatient[patient.id],
            );
          },
        );
      },
    );
  }

  Widget _buildPatientCard(
    PatientModel patient, {
    required bool isDoctor,
    MedicalRecordModel? pendingRecord,
  }) {
    final age = patient.umur;
    final needsDoctor = pendingRecord != null;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: needsDoctor ? const Color(0xFFFFFBEB) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: needsDoctor
              ? const Color(0xFFFCD34D)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: needsDoctor
                  ? const Color(0xFFFEF3C7)
                  : const Color(0xFFE0F2F1),
              child: Icon(
                needsDoctor
                    ? Icons.pending_actions_rounded
                    : Icons.person_outline_rounded,
                color: needsDoctor
                    ? const Color(0xFFB45309)
                    : const Color(0xFF0D9488),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.namaLengkap,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: needsDoctor
                          ? const Color(0xFF92400E)
                          : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'No. RM ${patient.noRm}'
                    '${age == null ? '' : '  •  $age tahun'}'
                    '${patient.jenisKelamin.isEmpty ? '' : '  •  ${patient.jenisKelamin}'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  if (pendingRecord != null) ...[
                    const SizedBox(height: 5),
                    Text(
                      'Kiriman perawat${pendingRecord.namaPerawat.isEmpty ? '' : ' • ${pendingRecord.namaPerawat}'} — perlu dilanjutkan dokter',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF92400E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (patient.riwayatAlergi.isNotEmpty &&
                      patient.riwayatAlergi.toLowerCase() != 'tidak ada') ...[
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 15,
                          color: Color(0xFFB45309),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Alergi: ${patient.riwayatAlergi}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => _openSoap(patient, draftRecord: pendingRecord),
              icon: Icon(
                needsDoctor
                    ? Icons.edit_note_rounded
                    : Icons.medical_services_outlined,
                size: 18,
              ),
              label: Text(
                needsDoctor
                    ? 'Lanjutkan SOAP'
                    : isDoctor
                    ? 'Periksa langsung'
                    : 'Mulai SOAP',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: needsDoctor
                    ? const Color(0xFFB45309)
                    : const Color(0xFF0D9488),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _messageState({
    required IconData icon,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: const Color(0xFF94A3B8)),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.people_alt_outlined),
                label: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
