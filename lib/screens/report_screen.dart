import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/report_provider.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({Key? key}) : super(key: key);

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late String _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateFormat('yyyy-MM').format(DateTime.now());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReportData(_selectedMonth);
    });
  }

  List<String> get _availableMonths {
    final now = DateTime.now();
    return List<String>.generate(12, (index) {
      final month = DateTime(now.year, now.month - index);
      return DateFormat('yyyy-MM').format(month);
    });
  }

  void _loadReportData(String month) {
    setState(() => _selectedMonth = month);
    Provider.of<ReportProvider>(
      context,
      listen: false,
    ).loadMonthlySummary(month);
  }

  Future<void> _exportReport() async {
    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    try {
      await reportProvider.exportReportToExcel(bulanTahun: _selectedMonth);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Laporan kunjungan berhasil diekspor ke Excel.'),
            backgroundColor: Colors.teal,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengekspor laporan: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ReportProvider>(context);
    final summary = provider.currentReportSummary;
    final diagnosis = _readCounts(summary?['diagnosisSummary']);
    final medications = _readCounts(summary?['obatSummary']);
    final treatments = _readCounts(summary?['tindakanSummary']);
    final monthlySummary =
        (summary?['ringkasanBulanan'] as List<dynamic>? ?? [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
    final visits = (summary?['detailKunjungan'] as List<dynamic>? ?? [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Laporan Kunjungan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Ringkasan kunjungan dan rujukan yang tersimpan di sistem.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              DropdownButton<String>(
                value: _availableMonths.contains(_selectedMonth)
                    ? _selectedMonth
                    : _availableMonths.first,
                items: _availableMonths
                    .map(
                      (month) =>
                          DropdownMenuItem(value: month, child: Text(month)),
                    )
                    .toList(),
                onChanged: (month) {
                  if (month != null) _loadReportData(month);
                },
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: provider.isLoading ? null : _exportReport,
                icon: const Icon(Icons.table_chart_rounded, size: 18),
                label: const Text('Unduh Excel'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0D9488)),
                  )
                : provider.error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Gagal memuat laporan: ${provider.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => _loadReportData(_selectedMonth),
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  )
                : summary == null
                ? const Center(
                    child: Text('Belum ada kunjungan pada periode ini.'),
                  )
                : ListView(
                    children: [
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          _buildSummaryCard(
                            'Total Kunjungan',
                            summary['totalKunjungan'] ?? 0,
                            Icons.people_outline_rounded,
                            Colors.teal,
                          ),
                          _buildSummaryCard(
                            'Pasien Baru',
                            summary['totalPasienBaru'] ?? 0,
                            Icons.person_add_alt_1_rounded,
                            Colors.blue,
                          ),
                          _buildSummaryCard(
                            'Pasien Lama',
                            summary['totalPasienLama'] ?? 0,
                            Icons.history_rounded,
                            Colors.indigo,
                          ),
                          _buildSummaryCard(
                            'Kunjungan Hari Ini',
                            summary['kunjunganHariIni'] ?? 0,
                            Icons.today_rounded,
                            Colors.cyan,
                          ),
                          _buildSummaryCard(
                            'Rujukan',
                            summary['totalRujukan'] ?? 0,
                            Icons.swap_horiz_rounded,
                            Colors.amber.shade800,
                          ),
                          _buildSummaryCard(
                            'Rujukan Hari Ini',
                            summary['rujukanHariIni'] ?? 0,
                            Icons.event_repeat_rounded,
                            Colors.deepOrange,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildMonthlySummaryTable(monthlySummary),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        crossAxisAlignment: WrapCrossAlignment.start,
                        children: [
                          _buildCountPanel('Diagnosis', diagnosis),
                          _buildCountPanel('Obat diresepkan', medications),
                          _buildCountPanel('Tindakan medis', treatments),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildVisitTable(visits),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Map<String, int> _readCounts(Object? value) {
    if (value is! Map) return {};
    return value.map(
      (key, count) => MapEntry(
        key.toString(),
        count is num ? count.toInt() : int.tryParse('$count') ?? 0,
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    Object value,
    IconData icon,
    Color color,
  ) {
    return SizedBox(
      width: 220,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountPanel(String title, Map<String, int> counts) {
    final entries = counts.entries.toList()
      ..sort((first, second) => second.value.compareTo(first.value));
    return SizedBox(
      width: 360,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF1E293B),
              ),
            ),
            const Divider(height: 20),
            if (entries.isEmpty)
              const Text(
                'Belum ada data pada bulan ini.',
                style: TextStyle(color: Color(0xFF64748B)),
              )
            else
              ...entries
                  .take(10)
                  .map(
                    (entry) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Expanded(child: Text(entry.key)),
                          Text(
                            '${entry.value}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitTable(List<Map<String, dynamic>> visits) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rincian Kunjungan dan Riwayat',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),
          if (visits.isEmpty)
            const Text(
              'Belum ada kunjungan pada bulan ini.',
              style: TextStyle(color: Color(0xFF64748B)),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Tanggal')),
                  DataColumn(label: Text('No. RM')),
                  DataColumn(label: Text('Nama Pasien')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Diagnosis')),
                  DataColumn(label: Text('Tindakan / Obat')),
                ],
                rows: visits.map((visit) {
                  final date = DateTime.tryParse(
                    '${visit['tanggalKunjungan'] ?? ''}',
                  );
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          date == null
                              ? '-'
                              : DateFormat('dd MMM yyyy').format(date),
                        ),
                      ),
                      DataCell(Text('${visit['noRm'] ?? '-'}')),
                      DataCell(
                        Text('${visit['namaPasien'] ?? '-'}'),
                        onTap: () => _showVisitDetails(visit),
                      ),
                      DataCell(Text('${visit['statusKunjungan'] ?? '-'}')),
                      DataCell(Text('${visit['assessment'] ?? '-'}')),
                      DataCell(
                        Text(
                          [visit['tindakanMedis'], visit['resepObat']]
                              .where((value) => '$value'.trim().isNotEmpty)
                              .join('; '),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMonthlySummaryTable(List<Map<String, dynamic>> rows) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Bulanan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Klik bulan untuk melihat rincian rekap kunjungan dan riwayat.',
            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            const Text(
              'Belum ada data pada bulan ini.',
              style: TextStyle(color: Color(0xFF64748B)),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Bulan')),
                  DataColumn(label: Text('Jumlah pasien')),
                  DataColumn(label: Text('Jumlah tindakan diagnostik')),
                  DataColumn(label: Text('Jumlah intervensi')),
                ],
                rows: rows.map((row) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text('${row['bulan'] ?? _selectedMonth}'),
                        onTap: () => _showMonthlySummaryDetails(row),
                      ),
                      DataCell(Text('${row['jumlahPasien'] ?? 0}')),
                      DataCell(Text('${row['jumlahTindakanDiagnostik'] ?? 0}')),
                      DataCell(Text('${row['jumlahIntervensi'] ?? 0}')),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  void _showMonthlySummaryDetails(Map<String, dynamic> summaryRow) {
    _showDetailsDialog(
      title: 'Rekap ${summaryRow['bulan'] ?? _selectedMonth}',
      rows: [
        'Bulan: ${summaryRow['bulan'] ?? _selectedMonth}',
        'Jumlah pasien: ${summaryRow['jumlahPasien'] ?? 0}',
        'Jumlah tindakan diagnostik: ${summaryRow['jumlahTindakanDiagnostik'] ?? 0}',
        'Jenis tindakan diagnostik: Interpretasi hasil lab dan foto rontgen',
        'Jumlah intervensi: ${summaryRow['jumlahIntervensi'] ?? 0}',
        'Rincian intervensi: ${summaryRow['rincianTindakanIntervensi'] ?? '-'}',
      ],
    );
  }

  void _showVisitDetails(Map<String, dynamic> visit) {
    _showDetailsDialog(
      title: 'Rincian kunjungan ${visit['namaPasien'] ?? '-'}',
      rows: [
        'Tanggal: ${visit['tanggalKunjungan'] ?? '-'}',
        'No. RM: ${visit['noRm'] ?? '-'}',
        'Status: ${visit['statusKunjungan'] ?? '-'}',
        'Subjective: ${visit['subjective'] ?? '-'}',
        'Objective: ${visit['objective'] ?? '-'}',
        'Diagnosis: ${visit['assessment'] ?? '-'}',
        'Plan / prognosis: ${visit['terapi'] ?? '-'}',
        'Riwayat penyakit: ${visit['riwayatPenyakit'] ?? '-'}',
        'Riwayat keluarga: ${visit['riwayatPenyakitKeluarga'] ?? '-'}',
        'Pemeriksaan penunjang: ${visit['pemeriksaanPenunjang'] ?? '-'}',
        'Tindakan medis: ${visit['tindakanMedis'] ?? '-'}',
        'Resep obat: ${visit['resepObat'] ?? '-'}',
        'Edukasi: ${visit['edukasi'] ?? '-'}',
      ],
    );
  }

  void _showDetailsDialog({required String title, required List<String> rows}) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rows
                  .map(
                    (row) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(row),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
