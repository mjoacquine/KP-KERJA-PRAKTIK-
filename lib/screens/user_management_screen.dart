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

  void _showEditUserDialog(BuildContext context, int index) {
    final staf = _stafList[index];
    final nameController = TextEditingController(text: staf.namaLengkap);
    final emailController = TextEditingController(text: staf.email);
    String selectedRole = staf.role;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            'Edit Data Staf',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap & Gelar', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Akun Login', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: const InputDecoration(labelText: 'Hak Akses Role', border: OutlineInputBorder()),
                  items: ['dokter', 'perawat'].map((role) => DropdownMenuItem(
                    value: role,
                    child: Text(role.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w600)),
                  )).toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => selectedRole = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488), foregroundColor: Colors.white),
              onPressed: () {
                final name = nameController.text.trim();
                final email = emailController.text.trim();
                if (name.isEmpty || email.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama dan email staf wajib diisi.'), backgroundColor: Colors.red),
                  );
                  return;
                }
                setState(() {
                  _stafList[index] = UserModel(
                    uid: staf.uid,
                    email: email,
                    namaLengkap: name,
                    role: selectedRole,
                  );
                });
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data staf berhasil diperbarui.'), backgroundColor: Colors.teal),
                );
              },
              child: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    ).then((_) {
      nameController.dispose();
      emailController.dispose();
    });
  }
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    bool isDoctor = authProvider.currentUser?.role.toLowerCase() == 'dokter';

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manajemen Pengguna & Staf Fasyankes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Kelola akun dokter dan perawat yang memiliki akses ke sistem.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddUserDialog(context),
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Tambah Akun Staf'),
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
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ListView.builder(
                  itemCount: _stafList.length,
                  itemBuilder: (context, index) {
                    final staf = _stafList[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF0D9488).withOpacity(0.1),
                        child: Icon(
                          staf.role == 'dokter' ? Icons.local_hospital : Icons.medical_services,
                          color: const Color(0xFF0D9488),
                        ),
                      ),
                      title: Text(staf.namaLengkap, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${staf.email} • Role: ${staf.role.toUpperCase()}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Chip(
                            label: Text(staf.role.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11)),
                            backgroundColor: staf.role == 'dokter' ? Colors.teal : Colors.blueGrey,
                          ),
                          IconButton(
                            tooltip: 'Edit data staf',
                            icon: const Icon(Icons.edit_outlined, color: Color(0xFF0D9488)),
                            onPressed: () => _showEditUserDialog(context, index),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}