import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../services/user_service.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({Key? key}) : super(key: key);

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final UserService _userService = UserService();

  Future<void> _showAddUserDialog() async {
    final account = await showDialog<_NewStaffAccount>(
      context: context,
      builder: (context) => const _AddStaffDialog(),
    );
    if (account == null || !mounted) return;

    try {
      final user = await _userService.createStaffAccount(
        namaLengkap: account.namaLengkap,
        email: account.email,
        password: account.password,
        role: account.role,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Akun ${user.role} ${user.namaLengkap} berhasil dibuat di Firebase.',
            ),
            backgroundColor: Colors.teal,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat akun staf: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _confirmDeleteUser(
    UserModel staff, {
    required String currentUserUid,
  }) async {
    if (staff.role != 'perawat' || staff.uid == currentUserUid) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus profil staf?'),
        content: Text(
          'Hapus profil ${staff.namaLengkap} (${staff.email}) dari collection '
          'users?\n\nAkun Firebase Authentication tidak ikut terhapus. '
          'Tanpa profil ini, akun tidak dapat masuk ke aplikasi. '
          'Profil akun yang sedang Anda gunakan tidak dapat dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus Profil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _userService.deleteUserProfile(staff.uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Profil ${staff.namaLengkap} dihapus. Akun Firebase Authentication '
              'masih aktif.',
            ),
            backgroundColor: Colors.orange.shade800,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus profil staf: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showEditNurseDialog(UserModel staff) async {
    if (staff.role != 'perawat') return;
    final update = await showDialog<_NurseProfileUpdate>(
      context: context,
      builder: (context) => _EditNurseDialog(staff: staff),
    );
    if (update == null || !mounted) return;

    try {
      await _userService.updateNurseProfile(
        uid: staff.uid,
        namaLengkap: update.namaLengkap,
        username: update.username,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profil perawat ${update.namaLengkap} diperbarui.'),
            backgroundColor: Colors.teal,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui profil perawat: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<AuthProvider>(context).currentUser;
    if (currentUser?.role.toLowerCase() != 'dokter') {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Akses terbatas. Manajemen akun staf hanya dapat digunakan oleh dokter.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF64748B)),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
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
                      'Manajemen Pengguna & Staf Fasyankes',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Akun dan role staf disimpan di Firebase Authentication dan Firestore.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _showAddUserDialog,
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Tambah Akun Staf'),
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
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _userService.getUsers(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Gagal memuat akun staf dari Firestore: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0D9488)),
                  );
                }

                final staff = snapshot.data!;
                final currentUserUid = currentUser?.uid ?? '';
                if (staff.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada profil staf di collection users.',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  );
                }

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: ListView.separated(
                    itemCount: staff.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      indent: 72,
                      color: Color(0xFFE2E8F0),
                    ),
                    itemBuilder: (context, index) => _buildStaffTile(
                      staff[index],
                      currentUserUid: currentUserUid,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffTile(UserModel staff, {required String currentUserUid}) {
    final isDoctor = staff.role == 'dokter';
    final roleColor = isDoctor ? const Color(0xFF0D9488) : Colors.blueGrey;
    final isCurrentUser = staff.uid == currentUserUid;
    final canEdit = staff.role == 'perawat';
    final canDelete = staff.role == 'perawat' && !isCurrentUser;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: roleColor.withOpacity(0.1),
        child: Icon(
          isDoctor ? Icons.local_hospital : Icons.medical_services,
          color: roleColor,
        ),
      ),
      title: Text(
        staff.namaLengkap,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text('${staff.email} • ${staff.role.toUpperCase()}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: canEdit
                ? 'Ubah profil perawat'
                : 'Profil dokter tidak dapat diubah',
            onPressed: canEdit ? () => _showEditNurseDialog(staff) : null,
            icon: const Icon(Icons.edit_outlined),
          ),
          Chip(
            label: Text(
              staff.role.toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
            backgroundColor: roleColor,
          ),
          IconButton(
            tooltip: isCurrentUser
                ? 'Profil akun yang sedang digunakan tidak dapat dihapus'
                : staff.role != 'perawat'
                ? 'Hanya akun perawat yang dapat dihapus'
                : 'Hapus profil perawat',
            onPressed: !canDelete
                ? null
                : () =>
                      _confirmDeleteUser(staff, currentUserUid: currentUserUid),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }
}

class _NewStaffAccount {
  final String namaLengkap;
  final String email;
  final String password;
  final String role;

  const _NewStaffAccount({
    required this.namaLengkap,
    required this.email,
    required this.password,
    required this.role,
  });
}

class _NurseProfileUpdate {
  final String namaLengkap;
  final String username;

  const _NurseProfileUpdate({
    required this.namaLengkap,
    required this.username,
  });
}

class _EditNurseDialog extends StatefulWidget {
  final UserModel staff;

  const _EditNurseDialog({required this.staff});

  @override
  State<_EditNurseDialog> createState() => _EditNurseDialogState();
}

class _EditNurseDialogState extends State<_EditNurseDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.staff.namaLengkap);
    _usernameController = TextEditingController(text: widget.staff.username);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _NurseProfileUpdate(
        namaLengkap: _nameController.text.trim(),
        username: _usernameController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Profil Perawat'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama lengkap',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama lengkap wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Username wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: widget.staff.email,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Email login',
                  helperText: 'Email Firebase Authentication tidak diubah dari layar ini.',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Simpan Perubahan'),
        ),
      ],
    );
  }
}

class _AddStaffDialog extends StatefulWidget {
  const _AddStaffDialog();

  @override
  State<_AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends State<_AddStaffDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'perawat';
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _NewStaffAccount(
        namaLengkap: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        role: _selectedRole,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text('Buat Akun Staf Firebase'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama lengkap dan gelar *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama staf wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email untuk login *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty || !email.contains('@')) {
                      return 'Masukkan alamat email yang valid.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Kata sandi awal *',
                    helperText: 'Minimal 6 karakter.',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? 'Tampilkan kata sandi'
                          : 'Sembunyikan kata sandi',
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                  validator: (value) => (value?.length ?? 0) < 6
                      ? 'Kata sandi harus minimal 6 karakter.'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Role akun',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'perawat', child: Text('PERAWAT')),
                    DropdownMenuItem(value: 'dokter', child: Text('DOKTER')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedRole = value);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D9488),
            foregroundColor: Colors.white,
          ),
          child: const Text('Buat Akun'),
        ),
      ],
    );
  }
}
