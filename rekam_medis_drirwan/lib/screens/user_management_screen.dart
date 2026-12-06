import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({Key? key}) : super(key: key);

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  // Simulasi daftar pengguna staf klinik
  final List<UserModel> _stafList = [
    UserModel(uid: '1', email: 'dr.irwan@klinik.com', namaLengkap: 'dr. Irwan, Sp.PD', role: 'dokter'),
    UserModel(uid: '2', email: 'perawat.siti@klinik.com', namaLengkap: 'Siti Rahma, A.Md.Kep', role: 'perawat'),
    UserModel(uid: '3', email: 'perawat.budi@klinik.com', namaLengkap: 'Budi Santoso, A.Md.Kep', role: 'perawat'),
  ];

  void _showAddUserDialog(BuildContext context) {
    final _nameController = TextEditingController();
    final _emailController = TextEditingController();
    String _selectedRole = 'perawat';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            'Tambah Akun Staf Baru',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap & Gelar', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email Akun Login', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: const InputDecoration(labelText: 'Hak Akses Role', border: OutlineInputBorder()),
                  items: ['dokter', 'perawat'].map((String role) {
                    return DropdownMenuItem(
                      value: role,
                      child: Text(role.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w600)),
                    );
                  }).toList(),
                  onChanged: (val) => setDialogState(() => _selectedRole = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488), foregroundColor: Colors.white),
              onPressed: () {
                if (_nameController.text.isNotEmpty && _emailController.text.isNotEmpty) {
                  setState(() {
                    _stafList.add(
                      UserModel(
                        uid: DateTime.now().millisecondsSinceEpoch.toString(),
                        email: _emailController.text.trim(),
                        namaLengkap: _nameController.text.trim(),
                        role: _selectedRole,
                      ),
                    );
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Akun staf berhasil ditambahkan!'), backgroundColor: Colors.teal),
                  );
                }
              },
              child: const Text('Simpan Akun'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    bool isDoctor = authProvider.currentUser?.role.toLowerCase() == 'dokter';

    // Pengamanan akses: Jika bukan dokter, tampilkan peringatan
    if (!isDoctor) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.lock_rounded, size: 64, color: Colors.amber),
              SizedBox(height: 16),
              Text(
                'Akses Terbatas\nMenu Manajemen Pengguna hanya dapat diakses oleh akun Dokter (Admin).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF64748B), height: 1.5),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bar Atas: Judul & Tombol Tambah Akun
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: