import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/patient_provider.dart';
import '../models/patient_model.dart';
import 'patient_form_dialog.dart';
import 'patient_detail_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({Key? key}) : super(key: key);

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Memulai stream untuk mendengarkan data pasien secara real-time saat layar dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PatientProvider>(
        context,
        listen: false,
      ).fetchPatientsStream();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patientProvider = Provider.of<PatientProvider>(context);

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bar Atas: Judul & Tombol Tambah Pasien
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manajemen Data Pasien',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Kelola identitas pasien, nomor rekam medis, dan riwayat alergi.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  // Tampilkan dialog form tambah pasien baru
                  showDialog(
                    context: context,
                    builder: (context) => const PatientFormDialog(),
                  );
                },
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Tambah Pasien Baru'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Kolom Pencarian Cepat Multi-Parameter
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                // Panggil fungsi pencarian dari provider
                patientProvider.searchPatients(value);
              },
              decoration: const InputDecoration(
                hintText: 'Cari nama, No. RM, NIK, telepon, atau alamat (toleran typo)...',
                hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                icon: Icon(Icons.search_rounded, color: Color(0xFF0D9488)),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Tabel Daftar Pasien
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: patientProvider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF0D9488),
                      ),
                    )
                  : patientProvider.error != null
                  ? Center(
                      child: Text(
                        'Gagal memuat pasien: ${patientProvider.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    )
                  : patientProvider.patients.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada data pasien atau pasien tidak ditemukan.',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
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
                                  'Nama Lengkap',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'NIK',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Umur',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'J.K.',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'No. Telepon',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Kontak Keluarga',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Alamat',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Riwayat Alergi',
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
                            rows: patientProvider.patients.map((
                              PatientModel patient,
                            ) {
                              return DataRow(
                                cells: [
                                  DataCell(
                                    Text(
                                      patient.noRm,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0D9488),
                                      ),
                                    ),
                                  ),
                                  DataCell(Text(patient.namaLengkap)),
                                  DataCell(Text(patient.nik)),
                                  DataCell(
                                    Text(
                                      patient.umur == null
                                          ? '-'
                                          : '${patient.umur} tahun',
                                    ),
                                  ),
                                  DataCell(Text(patient.jenisKelamin)),
                                  DataCell(Text(patient.noTelepon)),
                                  DataCell(
                                    Text(
                                      patient.noTeleponKeluarga.isEmpty
                                          ? '-'
                                          : '${patient.namaKontakKeluarga}: ${patient.noTeleponKeluarga}',
                                    ),
                                  ),
                                  DataCell(Text(patient.alamat)),
                                  DataCell(
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            patient.riwayatAlergi
                                                        .toLowerCase() !=
                                                    'tidak ada' &&
                                                patient.riwayatAlergi.isNotEmpty
                                            ? Colors.red.shade50
                                            : Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        patient.riwayatAlergi,
                                        style: TextStyle(
                                          color:
                                              patient.riwayatAlergi
                                                          .toLowerCase() !=
                                                      'tidak ada' &&
                                                  patient
                                                      .riwayatAlergi
                                                      .isNotEmpty
                                              ? Colors.red.shade700
                                              : Colors.green.shade700,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.visibility_rounded,
                                            color: Color(0xFF0D9488),
                                            size: 20,
                                          ),
                                          tooltip:
                                              'Lihat detail dan rekam medis',
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    PatientDetailScreen(
                                                      patient: patient,
                                                    ),
                                              ),
                                            );
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            color: Color(0xFF64748B),
                                            size: 20,
                                          ),
                                          tooltip: 'Edit data pasien',
                                          onPressed: () => showDialog(
                                            context: context,
                                            builder: (context) =>
                                                PatientFormDialog(
                                                  patientToEdit: patient,
                                                ),
                                          ),
                                        ),
                                      ],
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
          ),
        ],
      ),
    );
  }
}
