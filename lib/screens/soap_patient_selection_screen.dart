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
  String _query = '';

  @override
  void initState() {
    super.initState();
    _patientsStream = _patientService.getPatients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reloadPatients() {
    setState(() => _patientsStream = _patientService.getPatients());
  }

  void _openSoap(PatientModel patient) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => SoapFormScreen(
          patientId: patient.id,
          patientName: patient.namaLengkap,
          noRm: patient.noRm,
          riwayatAlergi: patient.riwayatAlergi,
          riwayatPenyakit: patient.riwayatPenyakit,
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
            isDoctor ? 'Antrean SOAP untuk Dokter' : 'Pilih Pasien untuk Pemeriksaan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isDoctor
                ? 'Pilih pasien yang sudah diperiksa perawat untuk melengkapi SOAP.'
                : 'Cari pasien terlebih dahulu untuk memulai pemeriksaan dan mengisi tanda vital.',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: isDoctor
                  ? 'Cari nama atau No. RM pasien di antrean'
                  : 'Cari nama, No. RM, NIK, telepon, atau alamat',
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
                ? _buildDoctorQueue()
                : StreamBuilder<List<PatientModel>>(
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

                final patients = _patientService.filterPatients(
                  snapshot.data!,
                  _query,
                );
                if (patients.isEmpty) {
                  final noPatients = snapshot.data!.isEmpty;
                  return _messageState(
                    icon: noPatients
                        ? Icons.person_add_alt_1_rounded
                        : Icons.search_off_rounded,
                    message: noPatients
                        ? 'Belum ada data pasien. Tambahkan pasien di Manajemen Pasien sebelum memulai SOAP.'
                        : 'Pasien tidak ditemukan. Periksa kembali kata pencarian.',
                    actionLabel: noPatients ? 'Buka Manajemen Pasien' : null,
                    onAction: noPatients ? widget.onOpenPatients : null,
                  );
                }

                return ListView.separated(
                  itemCount: patients.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _buildPatientCard(patients[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorQueue() {
    return StreamBuilder<List<MedicalRecordModel>>(
      stream: _medicalRecordService.getPendingDoctorAssessments(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _messageState(
            icon: Icons.cloud_off_rounded,
            message: 'Antrean pemeriksaan gagal dimuat: ${snapshot.error}',
          );
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF0D9488)),
          );
        }
        final records = snapshot.data!
            .where(
              (record) =>
                  record.namaPasien.toLowerCase().contains(
                    _query.toLowerCase(),
                  ) ||
                  record.noRm.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();
        if (records.isEmpty) {
          return _messageState(
            icon: _query.isEmpty
                ? Icons.assignment_turned_in_outlined
                : Icons.search_off_rounded,
            message: _query.isEmpty
                ? 'Belum ada pemeriksaan perawat yang menunggu dokter.'
                : 'Tidak ada pasien antrean yang cocok dengan pencarian.',
          );
        }
        return ListView.separated(
          itemCount: records.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _buildPendingRecordCard(
            context,
            records[index],
          ),
        );
      },
    );
  }

  Widget _buildPendingRecordCard(
    BuildContext context,
    MedicalRecordModel record,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: const Color(0xFFFFFBEB),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFFCD34D)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFFEF3C7),
              child: Icon(
                Icons.pending_actions_rounded,
                color: Color(0xFFB45309),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.namaPasien,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'No. RM ${record.noRm} • Diperiksa perawat: '
                    '${record.namaPerawat.isEmpty ? 'Tidak diketahui' : record.namaPerawat}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => SoapFormScreen(
                      patientId: record.patientId,
                      patientName: record.namaPasien,
                      noRm: record.noRm,
                      riwayatAlergi: record.riwayatAlergi,
                      draftRecord: record,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit_note_rounded, size: 18),
              label: const Text('Lengkapi SOAP'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB45309),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientCard(PatientModel patient) {
    final age = patient.umur;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFE0F2F1),
              child: Icon(
                Icons.person_outline_rounded,
                color: Color(0xFF0D9488),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.namaLengkap,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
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
              onPressed: () => _openSoap(patient),
              icon: const Icon(Icons.medical_services_outlined, size: 18),
              label: const Text('Mulai SOAP'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D9488),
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
