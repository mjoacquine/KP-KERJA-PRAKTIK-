import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/report_service.dart';
import '../widgets/desktop_sidebar.dart';
import '../widgets/top_header_bar.dart';

// Import halaman-halaman modul yang akan ditampilkan di dalam konten dashboard
import 'patient_list_screen.dart';
import 'soap_patient_selection_screen.dart';
import 'referral_list_screen.dart';
import 'report_screen.dart';
import 'user_management_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0; // Indeks menu aktif di sidebar
  double _sidebarWidth = 260;
  final ReportService _reportService = ReportService();
  late Future<Map<String, dynamic>> _dashboardSummary;

  @override
  void initState() {
    super.initState();
    _dashboardSummary = _loadDashboardSummary();
  }

  Future<Map<String, dynamic>> _loadDashboardSummary() {
    final now = DateTime.now();
    final month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    return _reportService.getMonthlyReportSummary(month);
  }

  void _refreshDashboard() {
    setState(() => _dashboardSummary = _loadDashboardSummary());
  }

  void _selectSectionForRole({
    required int doctorIndex,
    required int nurseIndex,
  }) {
    final role = context.read<AuthProvider>().currentUser?.role.toLowerCase();
    if (!mounted) return;
    setState(
      () => _selectedIndex = role == 'dokter' ? doctorIndex : nurseIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;
    bool isDoctor = currentUser?.role.toLowerCase() == 'dokter';

    // Daftar halaman yang sesuai dengan indeks menu sidebar
    // Dokter: [Dashboard, Pasien, SOAP, Rujukan, Manajemen User, Laporan]
    // Perawat: [Dashboard, Pasien, SOAP, Rujukan, Laporan]
    final List<Widget> doctorScreens = [
      _buildHomeOverview(context),
      const PatientListScreen(),
      SoapPatientSelectionScreen(
        onOpenPatients: () {
          if (mounted) setState(() => _selectedIndex = 1);
        },
      ),
      const ReferralListScreen(),
      const UserManagementScreen(),
      const ReportScreen(),
    ];

    final List<Widget> nurseScreens = [
      _buildHomeOverview(context),
      const PatientListScreen(),
      SoapPatientSelectionScreen(
        onOpenPatients: () {
          if (mounted) setState(() => _selectedIndex = 1);
        },
      ),
      const ReferralListScreen(),
      const ReportScreen(),
    ];

    // Tentukan layar aktif berdasarkan role
    List<Widget> activeScreens = isDoctor ? doctorScreens : nurseScreens;

    return Scaffold(
      body: Row(
        children: [
          // 1. Sidebar Navigasi Kiri (Otomatis menyesuaikan Dokter / Perawat)
          DesktopSidebar(
            width: _sidebarWidth,
            selectedIndex: _selectedIndex,
            onItemSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
          ),
          MouseRegion(
            cursor: SystemMouseCursors.resizeColumn,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragUpdate: (details) {
                setState(() {
                  _sidebarWidth = (_sidebarWidth + details.delta.dx)
                      .clamp(200.0, 420.0)
                      .toDouble();
                });
              },
              child: SizedBox(
                width: 8,
                child: Center(
                  child: Container(width: 1, color: const Color(0xFF334155)),
                ),
              ),
            ),
          ),

          // 2. Konten Utama di Sebelah Kanan
          Expanded(
            child: Column(
              children: [
                // Header Atas (Tanggal, Tombol Demo Expo, Profil Akun)
                const TopHeaderBar(),

                // Area Konten Dinamis Berdasarkan Menu yang Dipilih
                Expanded(
                  child: Container(
                    color: const Color(0xFFF8FAFC),
                    child:
                        activeScreens[_selectedIndex < activeScreens.length
                            ? _selectedIndex
                            : 0],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget Tampilan Ringkasan Beranda (Dashboard Overview)
  Widget _buildHomeOverview(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Operasional Fasyankes',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Data kunjungan dan rujukan diperbarui dari rekam medis.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang dashboard',
                onPressed: _refreshDashboard,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _dashboardSummary,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 40,
                          color: Color(0xFF64748B),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ringkasan dashboard gagal dimuat: ${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                        TextButton.icon(
                          onPressed: _refreshDashboard,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0D9488)),
                  );
                }

                final summary = snapshot.data!;
                final visits = List<Map<String, dynamic>>.from(
                  summary['detailKunjungan'] as List? ?? const [],
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _buildStatCard(
                          title: 'Kunjungan Hari Ini',
                          value: '${summary['kunjunganHariIni'] ?? 0} pasien',
                          icon: Icons.people_outline_rounded,
                          color: const Color(0xFF0D9488),
                          onTap: () => _selectSectionForRole(
                            doctorIndex: 5,
                            nurseIndex: 4,
                          ),
                        ),
                        _buildStatCard(
                          title: 'Kunjungan Bulan Ini',
                          value: '${summary['totalKunjungan'] ?? 0} pasien',
                          icon: Icons.bar_chart_rounded,
                          color: const Color(0xFF3B82F6),
                          onTap: () => _selectSectionForRole(
                            doctorIndex: 5,
                            nurseIndex: 4,
                          ),
                        ),
                        _buildStatCard(
                          title: 'Rujukan Aktif',
                          value: '${summary['rujukanAktif'] ?? 0} kasus',
                          icon: Icons.swap_horiz_rounded,
                          color: const Color(0xFFF59E0B),
                          onTap: () => _selectSectionForRole(
                            doctorIndex: 3,
                            nurseIndex: 3,
                          ),
                        ),
                        _buildStatCard(
                          title: 'Rujukan Hari Ini',
                          value: '${summary['rujukanHariIni'] ?? 0} kasus',
                          icon: Icons.event_repeat_rounded,
                          color: const Color(0xFF8B5CF6),
                          onTap: () => _selectSectionForRole(
                            doctorIndex: 3,
                            nurseIndex: 3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Kunjungan Terbaru Bulan Ini',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: visits.isEmpty
                          ? const Center(
                              child: Text(
                                'Belum ada data kunjungan untuk bulan ini.',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                            )
                          : ListView.separated(
                              itemCount: visits.length > 8 ? 8 : visits.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final visit = visits[index];
                                final patientName =
                                    visit['namaPasien']?.toString() ?? '';
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const CircleAvatar(
                                    backgroundColor: Color(0xFFE0F2F1),
                                    child: Icon(
                                      Icons.person_outline_rounded,
                                      color: Color(0xFF0D9488),
                                    ),
                                  ),
                                  title: Text(
                                    patientName.isEmpty
                                        ? 'Pasien ${visit['noRm'] ?? ''}'
                                        : patientName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${visit['assessment'] ?? 'Diagnosis belum dicatat'}'
                                    ' • ${visit['noRm'] ?? 'Tanpa No. RM'}',
                                  ),
                                  trailing: Text(
                                    _displayDate(
                                      visit['tanggalKunjungan']?.toString() ??
                                          '',
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _displayDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  // Helper Widget Kartu Statistik
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 260,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
