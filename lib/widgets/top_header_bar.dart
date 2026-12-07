import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/dummy_seeder_service.dart';

class TopHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const TopHeaderBar({Key? key}) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    // Format tanggal hari ini dalam bahasa Indonesia
    String formattedDate = DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.now());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Tanggal & Informasi Hari Ini
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, size: 20, color: Color(0xFF0D9488)),
              const SizedBox(width: 10),
              Text(
                formattedDate,
                style: const TextStyle(
                  color: Color(0xFF334155),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),

          // Tombol Demo Expo & Identitas Akun
          Row(
            children: [
              // Tombol Khusus Mode Demo Expo
              ElevatedButton.icon(
                onPressed: () async {
                  try {
                    DummySeederService seeder = DummySeederService();
                    await seeder.seedDemoData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Berhasil menyuntikkan data demo/dummy ke Firestore!'),
                        backgroundColor: Colors.teal,
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal seeding data: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.bolt_rounded, size: 18, color: Colors.amber),
                label: const Text('Mode Demo Expo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(width: 20),
              
              // Informasi Akun Aktif
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFF0D9488).withOpacity(0.1),
                    child: Text(
                      currentUser?.namaLengkap.isNotEmpty == true 
                          ? currentUser!.namaLengkap[0].toUpperCase() 
                          : 'U',
                      style: const TextStyle(
                        color: Color(0xFF0D9488),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        currentUser?.namaLengkap ?? 'Pengguna Fasyankes',
                        style: const TextStyle(
                          color: Color(0xFF1E293B),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        currentUser?.role ?? 'Staf',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}