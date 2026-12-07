import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/desktop_sidebar.dart';
import '../widgets/top_header_bar.dart';

// Import halaman-halaman modul yang akan ditampilkan di dalam konten dashboard
import 'patient_list_screen.dart';
import 'soap_form_screen.dart';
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
      SoapFormScreen(patientId: '', patientName: '', noRm: '', riwayatAlergi: '', onOpenPatients: () { if (mounted) setState(() => _selectedIndex = 1); }),
      const ReferralListScreen(),
      const UserManagementScreen(),
      const ReportScreen(),
    ];

    final List<Widget> nurseScreens = [
      _buildHomeOverview(context),
      const PatientListScreen(),
      SoapFormScreen(patientId: '', patientName: '', noRm: '', riwayatAlergi: '', onOpenPatients: () { if (mounted) setState(() => _selectedIndex = 1); }),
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
                  _sidebarWidth = (_sidebarWidth + details.delta.dx).clamp(200.0, 420.0).toDouble();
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
                    child: activeScreens[_selectedIndex < activeScreens.length ? _selectedIndex : 0],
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
          const Text(
            'Ringkasan Operasional Fasyankes',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Selamat datang kembali di sistem rekam medis terpadu Praktek Mandiri dr. Irwan.',
            style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 24),

          // Kartu Statistik Cepat (Grid 3 Kolom)
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Kunjungan Hari Ini',
                  value: '12 Pasien',
                  icon: Icons.people_outline_rounded,
                  color: const Color(0xFF0D9488),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Total Bulan Ini',
                  value: '148 Pasien',
                  icon: Icons.bar_chart_rounded,
                  color: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Rujukan Aktif',
                  value: '3 Kasus',
                  icon: Icons.swap_horiz_rounded,
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper Widget Kartu Statistik
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(fontSize: 18, color: Color(0xFF1E293B), fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}