import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/referral_service.dart';
import '../models/referral_model.dart';

class ReferralListScreen extends StatefulWidget {
  const ReferralListScreen({Key? key}) : super(key: key);

  @override
  State<ReferralListScreen> createState() => _ReferralListScreenState();
}

class _ReferralListScreenState extends State<ReferralListScreen> {
  final ReferralService _referralService = ReferralService();
  bool _isLoading = true;
  // Tipe data generik diperbaiki dengan lengkap
  List<ReferralModel> _referralList = [];

  @override
  void initState() {
    super.initState();
    _fetchReferrals();
  }

  // Mengambil data rujukan dari backend service
  void _fetchReferrals() async {
    setState(() => _isLoading = true);
    try {
      _referralService.getReferrals().listen((data) {
        if (mounted) {
          setState(() {
            _referralList = data;
            _isLoading = false;
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data rujukan: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bar Atas: Judul & Keterangan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pengelolaan Surat Rujukan Rumah Sakit',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Pantau daftar pasien yang dirujuk ke Faskes Lanjutan beserta status penanganannya.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fitur buat surat rujukan dapat diakses melalui Detail Pasien/SOAP.')),
                  );
                },
                icon: const Icon(Icons.note_add_rounded, size: 18),
                label: const Text('Buat Surat Rujukan Baru'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Tabel Daftar Rujukan
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF0D9488)))
                  : _referralList.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada data surat rujukan aktif.',
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                headingRowColor: MaterialStateProperty.all(const Color(0xFFF1F5F9)),
                                columns: const [
                                  DataColumn(label: Text('No. RM', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Nama Pasien', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Tanggal Rujukan', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Rumah Sakit Tujuan', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Diagnosa Rujukan', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Status Penanganan', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('Aksi', style: TextStyle(fontWeight: FontWeight.bold))),
                                ],
                                // Perbaikan mapping data baris tabel rujukan secara lengkap
                                rows: _referralList.map((ref) {
                                  return DataRow(cells: [
                                    DataCell(Text(ref.noRm)),
                                    DataCell(Text(ref.namaPasien)),
                                    DataCell(Text(ref.tanggalRujukan)),
                                    DataCell(Text(ref.rumahSakitTujuan)),
                                    DataCell(Text(ref.diagnosaRujukan)),
                                    DataCell(Text(ref.statusRujukan)),
                                    DataCell(
                                      IconButton(
                                        icon: const Icon(Icons.visibility, color: Color(0xFF0D9488)),
                                        onPressed: () {
                                          // Aksi lihat detail rujukan
                                        },
                                      ),
                                    ),
                                  ]);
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