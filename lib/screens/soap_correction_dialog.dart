import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/medical_record_model.dart';
import '../providers/soap_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/confirm_dialog.dart';

class SoapCorrectionDialog extends StatefulWidget {
  final MedicalRecordModel record;

  const SoapCorrectionDialog({Key? key, required this.record})
    : super(key: key);

  @override
  State<SoapCorrectionDialog> createState() => _SoapCorrectionDialogState();
}

class _SoapCorrectionDialogState extends State<SoapCorrectionDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _subjectiveController;
  late TextEditingController _objectiveController;
  late TextEditingController _assessmentController;
  late TextEditingController _planController;
  final TextEditingController _alasanKoreksiController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    // Mengisi form dengan data lama yang akan dikoreksi
    _subjectiveController = TextEditingController(
      text: widget.record.subjective,
    );
    _objectiveController = TextEditingController(text: widget.record.objective);
    _assessmentController = TextEditingController(
      text: widget.record.assessment,
    );
    _planController = TextEditingController(text: widget.record.plan);
  }

  @override
  void dispose() {
    _subjectiveController.dispose();
    _objectiveController.dispose();
    _assessmentController.dispose();
    _planController.dispose();
    _alasanKoreksiController.dispose();
    super.dispose();
  }

  void _submitCorrection() {
    if (_formKey.currentState!.validate()) {
      ConfirmDialog.show(
        context: context,
        title: 'Konfirmasi Koreksi Rekam Medis',
        message: 'Tindakan koreksi ini akan tercatat dalam log audit sistem (Audit Trail). Apakah Anda yakin ingin menyimpan perubahan ini?',
        confirmText: 'Simpan Koreksi',
        confirmColor: Colors.orange.shade800,
        onConfirm: () async {
          try {
            final soapProvider = Provider.of<SoapProvider>(
              context,
              listen: false,
            );
            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );

            String currentUserNama =
                authProvider.currentUser?.namaLengkap ?? 'Dokter Jaga';
            String alasanLengkap =
                'Dikoreksi oleh $currentUserNama: ${_alasanKoreksiController.text.trim()}';

            await soapProvider.correctRecord(
              recordId: widget.record.id,
              catatanKoreksi: alasanLengkap,
              sub: _subjectiveController.text.trim(),
              obj: _objectiveController.text.trim(),
              ass: _assessmentController.text.trim(),
              plan: _planController.text.trim(),
            );

            if (mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Koreksi rekam medis berhasil disimpan dengan log audit!',
                  ),
                  backgroundColor: Colors.teal,
                ),
              );
            }
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal melakukan koreksi: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Row(
        children: [
          Icon(
            Icons.edit_note_rounded,
            color: Colors.orange.shade800,
            size: 28,
          ),
          const SizedBox(width: 12),
          const Text(
            'Koreksi Rekam Medis (Audit Trail)',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFF1E293B),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 600,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ubah bagian SOAP yang keliru di bawah ini. Wajib menyertakan alasan koreksi untuk keperluan audit.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),

                // Alasan Koreksi (Wajib Diisi untuk Log Audit)
                TextFormField(
                  controller: _alasanKoreksiController,
                  decoration: InputDecoration(
                    labelText: 'Alasan Koreksi / Perubahan Data *',
                    hintText: 'Contoh: Koreksi dosis obat / ralat hasil pemeriksaan fisik',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Colors.orange.shade50.withOpacity(0.5),
                  ),
                  maxLines: 2,
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'Alasan koreksi wajib diisi untuk audit trail'
                      : null,
                ),
                const SizedBox(height: 20),

                // Subjective
                TextFormField(
                  controller: _subjectiveController,
                  decoration: const InputDecoration(
                    labelText: 'Subjective (S)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  validator: (val) =>
                      val!.isEmpty ? 'Subjective wajib diisi' : null,
                ),
                const SizedBox(height: 12),

                // Objective
                TextFormField(
                  controller: _objectiveController,
                  decoration: const InputDecoration(
                    labelText: 'Objective (O)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  validator: (val) =>
                      val!.isEmpty ? 'Objective wajib diisi' : null,
                ),
                const SizedBox(height: 12),

                // Assessment
                TextFormField(
                  controller: _assessmentController,
                  decoration: const InputDecoration(
                    labelText: 'Assessment (A)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      val!.isEmpty ? 'Assessment wajib diisi' : null,
                ),
                const SizedBox(height: 12),

                // Plan
                TextFormField(
                  controller: _planController,
                  decoration: const InputDecoration(
                    labelText: 'Plan / Prognosis (P)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  validator: (val) => val!.isEmpty ? 'Plan wajib diisi' : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Batal',
            style: TextStyle(
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _submitCorrection,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange.shade800,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Simpan Koreksi & Catat Log',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
