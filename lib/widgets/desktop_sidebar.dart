import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class DesktopSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final double width;

  const DesktopSidebar({
    Key? key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.width = 260,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    // Cek apakah pengguna saat ini adalah seorang Dokter atau bukan
    bool isDoctor = currentUser?.role.toLowerCase() == 'dokter';

    return Container(
      width: width,
      color: const Color(
        0xFF1E293B,
      ), // Warna tema latar belakang sidebar gelap elegan
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Sidebar / Identitas Fasyankes
          InkWell(
            onTap: () => onItemSelected(0),
            child: Container(
              padding: const EdgeInsets.all(20),
              color: const Color(0xFF0F172A),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFF0D9488),
                    child: Icon(Icons.local_hospital, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fasyankes dr. Irwan',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currentUser?.role ?? 'Staf Medis',
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFF334155)),

          // Daftar Menu Navigasi
          Expanded(
            child: Scrollbar(
              thumbVisibility: true,
              child: ScrollConfiguration(
                behavior: const MaterialScrollBehavior().copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.stylus,
                  },
                ),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  children: [
                    _buildNavItem(
                      index: 0,
                      icon: Icons.dashboard_rounded,
                      title: 'Dashboard',
                    ),
                    _buildNavItem(
                      index: 1,
                      icon: Icons.people_alt_rounded,
                      title: 'Manajemen Pasien',
                    ),
                    _buildNavItem(
                      index: 2,
                      icon: Icons.medical_services_rounded,
                      title: 'Pemeriksaan SOAP',
                    ),
                    _buildNavItem(
                      index: 3,
                      icon: Icons.swap_horiz_rounded,
                      title: 'Surat Rujukan',
                    ),

                    // Menu Khusus Dokter: Manajemen User / Staf
                    if (isDoctor)
                      _buildNavItem(
                        index: 4,
                        icon: Icons.admin_panel_settings_rounded,
                        title: 'Manajemen User',
                      ),

                    // Laporan hanya tersedia untuk dokter.
                    if (isDoctor)
                      _buildNavItem(
                        index: 5,
                        icon: Icons.bar_chart_rounded,
                        title: 'Laporan',
                      ),
                  ],
                ),
              ),
            ),
          ),

          const Divider(height: 1, color: Color(0xFF334155)),

          // Tombol Keluar (Logout)
          Padding(
            padding: const EdgeInsets.all(12),
            child: InkWell(
              onTap: () async {
                try {
                  await authProvider.logout();
                  if (context.mounted) {
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil('/', (route) => false);
                  }
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Gagal keluar: $error')),
                    );
                  }
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.red.withOpacity(0.1),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Keluar Aplikasi',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widget untuk Item Menu Sidebar
  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String title,
  }) {
    bool isSelected = selectedIndex == index;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: isSelected ? const Color(0xFF0D9488) : Colors.transparent,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? Colors.white : const Color(0xFF94A3B8),
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        onTap: () => onItemSelected(index),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        dense: true,
      ),
    );
  }
}
