import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/patient_model.dart';
import '../models/medical_record_model.dart';
import '../providers/soap_provider.dart';
import '../services/pdf_print_service.dart';
import '../widgets/allergy_alert_banner.dart';

class PatientDetailScreen extends StatefulWidget {
  final PatientModel patient;

  const PatientDetailScreen({Key? key, required this.patient})
    : super(key: key);

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Tarik data riwayat medis pasien berdasarkan ID pasien
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SoapProvider>(
        context,
        listen: false,
      ).fetchPatientHistory(widget.patient.id);
    });
  }

  Future<void> _downloadMedicalHistory(List<MedicalRecordModel> records) async {
    if (records.isEmpty) return;

    try {
      await PdfPrintService().shareMedicalHistory(
        namaPasien: widget.patient.namaLengkap,
        noRm: widget.patient.noRm,
        riwayatAlergi: widget.patient.riwayatAlergi,
        records: records,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Rekam medis gagal diunduh: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final soapProvider = Provider.of<SoapProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Riwayat pasien: ${widget.patient.namaLengkap}'),
        backgroundColor: const Color(0xFF0D9488),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed:
                soapProvider.isLoading || soapProvider.patientHistory.isEmpty
                ? null
                : () => _downloadMedicalHistory(soapProvider.patientHistory),
            icon: const Icon(Icons.download_rounded),
            label: const Text('Unduh rekam medis'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white54,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Peringatan Alergi Otomatis
            AllergyAlertBanner(riwayatAlergi: widget.patient.riwayatAlergi),

            // Kartu Informasi Profil Pasien
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFF0D9488),
                    child: Icon(
                      Icons.person_rounded,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.patient.namaLengkap,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D9488).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                widget.patient.noRm,
                                style: const TextStyle(
                                  color: Color(0xFF0D9488),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildInfoItem('NIK', widget.patient.nik),
                            const SizedBox(width: 24),
                            _buildInfoItem(
                              'Jenis Kelamin',
                              widget.patient.jenisKelamin,
                            ),
                            const SizedBox(width: 24),
                            _buildInfoItem(
                              'Gol. Darah',
                              widget.patient.golonganDarah,
                            ),
                            const SizedBox(width: 24),
                            _buildInfoItem(
                              'No. Telepon',
                              widget.patient.noTelepon,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _buildInfoItem('Alamat', widget.patient.alamat),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 24,
                          runSpacing: 8,
                          children: [
                            _buildInfoItem(
                              'Kontak keluarga',
                              widget.patient.namaKontakKeluarga.isEmpty
                                  ? '-'
                                  : '${widget.patient.namaKontakKeluarga} '
                                        '${widget.patient.noTeleponKeluarga}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 24,
                          runSpacing: 8,
                          children: [
                            _buildInfoItem(
                              'Umur',
                              widget.patient.umur == null
                                  ? '-'
                                  : '${widget.patient.umur} tahun',
                            ),
                            _buildInfoItem(
                              'Penyakit bawaan',
                              widget.patient.riwayatPenyakit,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Riwayat Kunjungan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),

            // Daftar Linimasa Rekam Medis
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
                  : soapProvider.patientHistory.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada riwayat rekam medis untuk pasien ini.',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: soapProvider.patientHistory.length,
                      itemBuilder: (context, index) {
                        MedicalRecordModel record =
                            soapProvider.patientHistory[index];

                        // Format tanggal kunjungan
                        String formattedDate = record.tanggalKunjungan;
                        try {
                          DateTime dt = DateTime.parse(record.tanggalKunjungan);
                          formattedDate = DateFormat(
                            'dd MMM yyyy, HH:mm',
                            'id_ID',
                          ).format(dt);
                        } catch (_) {}

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Kunjungan
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.event_note_rounded,
                                        size: 20,
                                        color: Color(0xFF0D9488),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        formattedDate,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Flexible(
                                    child: Text(
                                      record.statusSoap == 'menunggu_dokter'
                                          ? 'Menunggu dokter • Perawat: '
                                                '${record.namaPerawat.isEmpty ? '-' : record.namaPerawat}'
                                          : 'Dokter: ${record.namaDokter.isEmpty ? '-' : record.namaDokter}',
                                      textAlign: TextAlign.right,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(
                                height: 20,
                                color: Color(0xFFF1F5F9),
                              ),

                              // Isi SOAP
                              _buildSoapRow(
                                'S (Subjective):',
                                record.subjective,
                              ),
                              const SizedBox(height: 6),
                              _buildSoapRow('O (Objective):', record.objective),
                              const SizedBox(height: 6),
                              _buildSoapRow(
                                'A (Assessment):',
                                record.assessment,
                              ),
                              const SizedBox(height: 6),
                              _buildSoapRow(
                                'P (Plan / Prognosis):',
                                record.plan,
                              ),
                              if (record.riwayatPenyakit.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                _buildSoapRow(
                                  'Riwayat penyakit:',
                                  record.riwayatPenyakit,
                                ),
                              ],
                              if (record
                                  .riwayatPenyakitKeluarga
                                  .isNotEmpty) ...[
                                const SizedBox(height: 6),
                                _buildSoapRow(
                                  'Riwayat keluarga:',
                                  record.riwayatPenyakitKeluarga,
                                ),
                              ],
                              if (record.pemeriksaanFisik.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                _buildSoapRow(
                                  'Pemeriksaan fisik:',
                                  record.pemeriksaanFisik,
                                ),
                              ],
                              if (record.tindakanMedis.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                _buildSoapRow(
                                  'Tindakan medis:',
                                  record.tindakanMedis,
                                ),
                              ],
                              if (record.pemeriksaanPenunjang.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                _buildSoapRow(
                                  'Penunjang:',
                                  record.pemeriksaanPenunjang,
                                ),
                              ],
                              if (record.resepObat.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                _buildSoapRow(
                                  'Resep:',
                                  record.resepObat
                                      .map(
                                        (obat) =>
                                            '${obat['namaObat'] ?? ''} '
                                            '${obat['jumlah'] ?? ''} '
                                            '${obat['aturanPakai'] ?? ''}',
                                      )
                                      .join('; '),
                                ),
                              ],
                              if (record.kepatuhanTerapi.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                _buildSoapRow(
                                  'Kepatuhan terapi:',
                                  record.kepatuhanTerapi,
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  Widget _buildSoapRow(String label, String content) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Color(0xFF0D9488),
            ),
          ),
        ),
        Expanded(
          child: Text(
            content,
            style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
          ),
        ),
      ],
    );
  }
}
