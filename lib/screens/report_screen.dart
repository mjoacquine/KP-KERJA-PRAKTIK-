import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/report_provider.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({Key? key}) : super(key: key);

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  // Pilihan bulan rekapitulasi (Format: YYYY-MM)
  String _selectedMonth = '2026-12';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ReportProvider>(
        context,
        listen: false,
      ).loadMonthlySummary(_selectedMonth);
    });
  }

  void _loadReportData(String bulan) {
    setState(() {
      _selectedMonth = bulan;
    });
    Provider.of<ReportProvider>(
      context,
      listen: false,
    ).loadMonthlySummary(bulan);
  }

  @override
  Widget build(BuildContext context) {
    final reportProvider = Provider.of<ReportProvider>(context);
    final summary = reportProvider.currentReportSummary;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bar Atas: Judul & Tombol Ekspor Excel
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rekapitulasi Laporan Bulanan Fasyankes',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Statistik kunjungan pasien, diagnosis, pemakaian obat, dan rekap rujukan.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              Row(
                children: [
                  // Dropdown Pilih Bulan
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: DropdownButton<String>(
                      value: _selectedMonth,
                      underline: const SizedBox(),
                      items: ['2026-10', '2026-11', '2026-12'].map((
                        String val,
                      ) {
                        return DropdownMenuItem(
                          value: val,
                          child: Text(
                            'Bulan: $val',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) _loadReportData(val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Tombol Ekspor ke Excel
                  ElevatedButton.icon(
                    onPressed: reportProvider.isLoading
                        ? null
                        : () async {
                            try {
                              // Data kunjungan dummy / dari summary untuk diexport
                              List<Map<String, dynamic>> dummyDetailKunjungan =
                                  [
                                    {
                                      'noRm': 'RM-2026-001',
                                      'namaPasien': 'Budi Santoso',
                                      'tanggalKunjungan': '2026-12-01',
                                      'assessment': 'Common Cold',
                                      'terapi': 'Paracetamol',
                                      'namaDokter': 'dr. Irwan',
                                    },
                                    {
                                      'noRm': 'RM-2026-002',
                                      'namaPasien': 'Siti Aminah',
                                      'tanggalKunjungan': '2026-12-02',
                                      'assessment': 'ISPA',
                                      'terapi': 'Ambroxol',
                                      'namaDokter': 'dr. Irwan',
                                    },
                                  ];

                              await reportProvider.exportReportToExcel(
                                bulanTahun: _selectedMonth,
                                detailKunjungan: dummyDetailKunjungan,
                              );

                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Laporan bulanan berhasil diexport ke Excel!',
                                    ),
                                    backgroundColor: Colors.teal,
                                  ),
                                );
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Gagal mengexport laporan: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.table_chart_rounded, size: 18),
                    label: const Text('Ekspor ke Excel (.xlsx)'),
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
            ],
          ),
          const SizedBox(height: 24),

          // Area Konten Utama Laporan
          Expanded(
            child: reportProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0D9488)),
                  )
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Kartu Ringkasan Statistik
                        Row(
                          children: [
                            Expanded(
                              child: _buildSummaryCard(
                                'Total Kunjungan',
                                summary?['totalKunjungan']?.toString() ?? '148',
                                Icons.people_outline_rounded,
                                Colors.teal,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildSummaryCard(
                                'Pasien Laki-laki',
                                summary?['pasienLaki']?.toString() ?? '82',
                                Icons.male_rounded,
                                Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildSummaryCard(
                                'Pasien Perempuan',
                                summary?['pasienPerempuan']?.toString() ?? '66',
                                Icons.female_rounded,
                                Colors.pink,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildSummaryCard(
                                'Kasus Rujukan',
                                summary?['totalRujukan']?.toString() ?? '5',
                                Icons.swap_horiz_rounded,
                                Colors.amber.shade800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Tabel Rekap Diagnosis Teratas & Penggunaan Obat
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Diagnosis Terbanyak
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '10 Diagnosis Penyakit Teratas (ICD-10)',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    const Divider(height: 20),
                                    _buildReportRow(
                                      '1. J00 - Acute Nasopharyngitis (Common Cold)',
                                      '45 Kasus',
                                    ),
                                    _buildReportRow(
                                      '2. J06.9 - Acute Upper Respiratory Infection',
                                      '32 Kasus',
                                    ),
                                    _buildReportRow(
                                      '3. I10 - Essential (Primary) Hypertension',
                                      '24 Kasus',
                                    ),
                                    _buildReportRow(
                                      '4. K29.7 - Gastritis, unspecified',
                                      '18 Kasus',
                                    ),
                                    _buildReportRow(
                                      '5. M54.5 - Low back pain',
                                      '12 Kasus',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),

                            // Pemakaian Obat Terbanyak
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Rekapitulasi Pemakaian Obat Terbanyak',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    const Divider(height: 20),
                                    _buildReportRow(
                                      'Paracetamol 500mg Tablet',
                                      '120 Strip',
                                    ),
                                    _buildReportRow(
                                      'Ambroxol Syrup 60ml',
                                      '45 Botol',
                                    ),
                                    _buildReportRow(
                                      'Antasida Doen Tablet',
                                      '85 Strip',
                                    ),
                                    _buildReportRow(
                                      'Amlodipine 5mg Tablet',
                                      '60 Tablet',
                                    ),
                                    _buildReportRow(
                                      'Vitamin B Complex',
                                      '90 Strip',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportRow(String label, String count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
            ),
          ),
          Text(
            count,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D9488),
            ),
          ),
        ],
      ),
    );
  }
}
