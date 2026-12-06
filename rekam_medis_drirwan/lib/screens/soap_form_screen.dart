import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/medical_record_model.dart';
import '../providers/soap_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/allergy_alert_banner.dart';
import '../widgets/confirm_dialog.dart';

class SoapFormScreen extends StatefulWidget {
  final String patientId;
  final String patientName;
  final String noRm;
  final String riwayatAlergi;

  const SoapFormScreen({
    Key? key,
    required this.patientId,
    required this.patientName,
    required this.noRm,
    required this.riwayatAlergi,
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
  final TextEditingController _planController = TextEditingController();

  // List dinamis untuk resep obat
  final List> _resepList = [];

  @override
  void initState() {
    super.initState();
    if (widget.patientId.isNotEmpty) {
      // Tarik riwayat medis pasien di panel kanan secara otomatis
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<SoapProvider>(context, listen: false).fetchPatientHistory(widget.patientId);
      });
    }
  }

  @override
  void dispose() {
    _subjectiveController.dispose();
    _objectiveController.dispose();
    _assessmentController.dispose();
    _planController.dispose();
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
        const SnackBar(content: Text('Pilih pasien terlebih dahulu dari daftar pasien!'), backgroundColor: Colors.red),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      ConfirmDialog.show(
        context: context,
        title: 'Konfirmasi Simpan Rekam Medis',
        message: 'Apakah Anda yakin data SOAP dan resep obat untuk pasien ${widget.patientName} sudah benar?',
        confirmText: 'Simpan Rekam Medis',
        onConfirm: () async {
          try {
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            final soapProvider = Provider.of<SoapProvider>(context, listen: false);

            // Kumpulkan data resep obat
            List> resepData = _resepList.map((item) {
              return {
                'namaObat': item['namaObat']!.text.trim(),
                'jumlah': item['jumlah']!.text.trim(),
                'aturanPakai': item['aturanPakai']!.text.trim(),
              };
            }).toList();

            MedicalRecordModel newRecord = MedicalRecordModel(
              id: '',
              patientId: widget.patientId,
              tanggalKunjungan: DateTime.now().toIso8601String(),
              subjective: _subjectiveController.text.trim(),
              objective: _objectiveController.text.trim(),
              assessment: _assessmentController.text.trim(),
              plan: _planController.text.trim(),
              namaDokter: authProvider.currentUser?.namaLengkap ?? 'dr. Irwan',
              resepObat: resepData,
              isCorrected: false,
              catatanKoreksi: '',
            );

            await soapProvider.saveSoapRecord(newRecord);

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pemeriksaan SOAP berhasil disimpan!'), backgroundColor: Colors.teal),
              );
              Navigator.pop(context);
            }
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Gagal menyimpan: $e'), backgroundColor: Colors.red),
            );
          }
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final soapProvider = Provider.of<SoapProvider>(context);

    // Jika diakses langsung tanpa memilih pasien dari menu sidebar
    if (widget.patientId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pemeriksaan SOAP'), backgroundColor: const Color(0xFF0D9488)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.medication_rounded, size: 64, color: Color(0xFF94A3B8)),
              const SizedBox(height: 16),
              const Text(
                'Silakan pilih pasien terlebih dahulu melalui menu "Manajemen Pasien"\nkemudian klik tombol "Mulai Pemeriksaan SOAP".',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488), foregroundColor: Colors.white),
                onPressed: () => Navigator.pushReplacementNamed(context, '/patients'),
                child: const Text('Buka Daftar Pasien'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Pemeriksaan Klinis: ${widget.patientName} (${widget.noRm})'),
        backgroundColor: const Color(0xFF0D9488),
        foregroundColor: Colors.white,
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ----------------------------------------------------
          // SIS KIRI: Form Input SOAP & Resep Obat (Lebih Luas)
          // ----------------------------------------------------
          Expanded(
            flex: 6,
            child: Container(
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    const Text(
                      'Formulasi Pemeriksaan Klinis (SOAP)',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    ),
                    const SizedBox(height: 16),

                    // Subjective
                    TextFormField(
                      controller: _subjectiveController,
                      decoration: const InputDecoration(
                        labelText: 'S - Subjective (Keluhan Utama & Anamnesis)',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                      validator: (val) => val!.isEmpty ? 'Subjective wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),

                    // Objective
                    TextFormField(
                      controller: _objectiveController,
                      decoration: const InputDecoration(
                        labelText: 'O - Objective (Pemeriksaan Fisik & Tanda Vital)',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                      validator: (val) => val!.isEmpty ? 'Objective wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),

                    // Assessment
                    TextFormField(
                      controller: _assessmentController,
                      decoration: const InputDecoration(
                        labelText: 'A - Assessment (Diagnosis / Kode ICD-10)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val!.isEmpty ? 'Assessment wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),

                    // Plan
                    TextFormField(
                      controller: _planController,
                      decoration: const InputDecoration(
                        labelText: 'P - Plan (Rencana Terapi, Tindakan & Edukasi)',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 2,
                      validator: (val) => val!.isEmpty ? 'Plan wajib diisi' : null,
                    ),
                    const SizedBox(height: 24),

                    // Bagian Resep Obat
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Resep Obat (E-Prescription)',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                        ),
                        TextButton.icon(
                          onPressed: _addResepRow,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Tambah Obat'),
                          style: TextButton.styleFrom(foregroundColor: const Color(0xFF0D9488)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Daftar Item Resep Obat
                    ..._resepList.asMap().entries.map((entry) {
                      int index = entry.key;
                      var item = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                controller: item['namaObat'],
                                decoration: const InputDecoration(labelText: 'Nama Obat & Dosis', isDense: true, border: OutlineInputBorder()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 1,
                              child: TextFormField(
                                controller: item['jumlah'],
                                decoration: const InputDecoration(labelText: 'Jumlah', isDense: true, border: OutlineInputBorder()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                controller: item['aturanPakai'],
                                decoration: const InputDecoration(labelText: 'Aturan Pakai', isDense: true, border: OutlineInputBorder()),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_rounded, color: Colors.redAccent),
                              onPressed: () => _removeResepRow(index),
                            ),
                          ],
                        ),
                      );
                    }).toList(),

                    const SizedBox(height: 32),

                    // Tombol Simpan
                    SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: soapProvider.isLoading ? null : _submitSoap,
                        icon: const Icon(Icons.save_rounded, color: Colors.white),
                        label: const Text('SIMPAN REKAM MEDIS & SELESAI', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D9488),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const VerticalDivider(width: 1, color: Color(0xFFE2E8F0)),

          // ----------------------------------------------------
          // SISI KANAN: Panel Otomatis Riwayat & Alergi Pasien
          // ----------------------------------------------------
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
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 16),

                  // Banner Peringatan Alergi Otomatis
                  AllergyAlertBanner(riwayatAlergi: widget.riwayatAlergi),

                  const SizedBox(height: 8),
                  const Text(
                    'Riwayat Kunjungan Sebelumnya:',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                  ),
                  const SizedBox(height: 12),

                  // Daftar Linimasa Riwayat Medis di Sisi Kanan
                  Expanded(
                    child: soapProvider.isLoading
                        ? const Center(child: CircularProgressIndicator(color: Color(0xFF0D9488)))
                        : soapProvider.patientHistory.isEmpty
                            ? const Center(
                                child: Text(
                                  'Belum ada riwayat kunjungan terdahulu.',
                                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                                ),
                              )
                            : ListView.builder(
                                itemCount: soapProvider.patientHistory.length,
                                itemBuilder: (context, index) {
                                  MedicalRecordModel record = soapProvider.patientHistory[index];
                                  String formattedDate = record.tanggalKunjungan;
                                  try {
                                    DateTime dt = DateTime.parse(record.tanggalKunjungan);
                                    formattedDate = DateFormat('dd MMM yyyy', 'id_ID').format(dt);
                                  } catch (_) {}

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(formattedDate, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0D9488))),
                                            Text(record.namaDokter, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text('Dx: ${record.assessment}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E293B))),
                                        const SizedBox(height: 2),
                                        Text('Terapi: ${record.plan}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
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
}