import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/patient_model.dart';
import '../providers/patient_provider.dart';

class PatientFormDialog extends StatefulWidget {
  final PatientModel? patientToEdit; // Jika null, berarti mode tambah baru. Jika ada, mode edit.

  const PatientFormDialog({Key? key, this.patientToEdit}) : super(key: key);

  @override
  State<PatientFormDialog> createState() => _PatientFormDialogState();
}

class _PatientFormDialogState extends State<PatientFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _namaController;
  late TextEditingController _nikController;
  late TextEditingController _noRmController;
  late TextEditingController _tanggalLahirController;
  late TextEditingController _alamatController;
  late TextEditingController _noTeleponController;
  late TextEditingController _riwayatAlergiController;
  
  String _jenisKelamin = 'Laki-laki';
  String _golonganDarah = 'O';

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan data lama jika mode edit, atau kosong jika tambah baru
    final p = widget.patientToEdit;
    _namaController = TextEditingController(text: p?.namaLengkap ?? '');
    _nikController = TextEditingController(text: p?.nik ?? '');
    _noRmController = TextEditingController(text: p?.noRm ?? 'RM-2026-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}');
    _tanggalLahirController = TextEditingController(text: p?.tanggalLahir ?? '1995-01-01');
    _alamatController = TextEditingController(text: p?.alamat ?? '');
    _noTeleponController = TextEditingController(text: p?.noTelepon ?? '');
    _riwayatAlergiController = TextEditingController(text: p?.riwayatAlergi ?? 'Tidak ada');
    
    if (p != null) {
      _jenisKelamin = p.jenisKelamin.isNotEmpty ? p.jenisKelamin : 'Laki-laki';
      _golonganDarah = p.golonganDarah.isNotEmpty ? p.golonganDarah : 'O';
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _noRmController.dispose();
    _tanggalLahirController.dispose();
    _alamatController.dispose();
    _noTeleponController.dispose();
    _riwayatAlergiController.dispose();
    super.dispose();
  }

  void _saveForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final patientProvider = Provider.of<PatientProvider>(context, listen: false);

        PatientModel newPatient = PatientModel(
          id: widget.patientToEdit?.id ?? '',
          noRm: _noRmController.text.trim(),
          namaLengkap: _namaController.text.trim(),
          nik: _nikController.text.trim(),
          tanggalLahir: _tanggalLahirController.text.trim(),
          jenisKelamin: _jenisKelamin,
          alamat: _alamatController.text.trim(),
          noTelepon: _noTeleponController.text.trim(),
          riwayatAlergi: _riwayatAlergiController.text.trim(),
          golonganDarah: _golonganDarah,
        );

        if (widget.patientToEdit == null) {
          await patientProvider.addPatient(newPatient);
        } else {
          // Jika implementasi edit ada di service/provider, panggil di sini
        }

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data pasien berhasil disimpan!'),
              backgroundColor: Colors.teal,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan data pasien: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.patientToEdit != null;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(
        isEdit ? 'Edit Data Pasien' : 'Pendaftaran Pasien Baru',
        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
      ),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // No. RM & NIK
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _noRmController,
                        decoration: const InputDecoration(labelText: 'No. Rekam Medis (Auto)', border: OutlineInputBorder()),
                        readOnly: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _nikController,
                        decoration: const InputDecoration(labelText: 'NIK KTP', border: OutlineInputBorder()),
                        validator: (val) => val!.isEmpty ? 'NIK wajib diisi' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Nama Lengkap
                TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap Pasien', border: OutlineInputBorder()),
                  validator: (val) => val!.isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 16),

                // Jenis Kelamin & Golongan Darah
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _jenisKelamin,
                        decoration: const InputDecoration(labelText: 'Jenis Kelamin', border: OutlineInputBorder()),
                        items: ['Laki-laki', 'Perempuan'].map((String val) {
                          return DropdownMenuItem(value: val, child: Text(val));
                        }).toList(),
                        onChanged: (val) => setState(() => _jenisKelamin = val!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _golonganDarah,
                        decoration: const InputDecoration(labelText: 'Golongan Darah', border: OutlineInputBorder()),
                        items: ['A', 'B', 'AB', 'O', '-'].map((String val) {
                          return DropdownMenuItem(value: val, child: Text(val));
                        }).toList(),
                        onChanged: (val) => setState(() => _golonganDarah = val!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Tanggal Lahir & No Telepon
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _tanggalLahirController,
                        decoration: const InputDecoration(labelText: 'Tanggal Lahir (YYYY-MM-DD)', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _noTeleponController,
                        decoration: const InputDecoration(labelText: 'No. Telepon / WhatsApp', border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Alamat
                TextFormField(
                  controller: _alamatController,
                  decoration: const InputDecoration(labelText: 'Alamat Domisili', border: OutlineInputBorder()),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                // Riwayat Alergi (Penting untuk Banner Peringatan)
                TextFormField(
                  controller: _riwayatAlergiController,
                  decoration: const InputDecoration(
                    labelText: 'Riwayat Alergi (Contoh: Alergi Amoxicillin / Tidak ada)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D9488),
            foregroundColor: Colors.white,
          ),
          onPressed: _saveForm,
          child: const Text('Simpan Data'),
        ),
      ],
    );
  }
}