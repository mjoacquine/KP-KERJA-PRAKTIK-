import 'package:flutter/material.dart';
import '../../models/pasien_model.dart';

class PasienListScreen extends StatefulWidget {
  const PasienListScreen({super.key});

  @override
  State<PasienListScreen> createState() => _PasienListScreenState();
}

class _PasienListScreenState extends State<PasienListScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<PasienModel> _daftarPasien = const [
    PasienModel(
      noRekamMedis: 'RM-2026-0001',
      namaPasien: 'Budi Santoso',
      nik: '1671011205880001',
      umur: 38,
      jenisKelamin: 'Laki-laki',
      alamat: 'Jl. Dr. M. Isa No. 12, Palembang',
      noTelepon: '081234567890',
      riwayatAlergi: 'Amoksisilin',
      penyakitBawaan: 'Hipertensi',
      statusKunjungan: 'Pasien Lama',
    ),
    PasienModel(
      noRekamMedis: 'RM-2026-0002',
      namaPasien: 'Siti Rahmawati',
      nik: '1671015409950002',
      umur: 31,
      jenisKelamin: 'Perempuan',
      alamat: 'Jl. Slamet Riady Lrg. Jambu, Palembang',
      noTelepon: '082198765432',
      riwayatAlergi: 'Tidak ada',
      penyakitBawaan: 'Asma ringan',
      statusKunjungan: 'Pasien Lama',
    ),
    PasienModel(
      noRekamMedis: 'RM-2026-0003',
      namaPasien: 'Andi Wijaya',
      nik: '1671012002010003',
      umur: 25,
      jenisKelamin: 'Laki-laki',
      alamat: 'Jl. Mayor Memet Sastra Wirya, Palembang',
      noTelepon: '085277889900',
      riwayatAlergi: 'Udang',
      penyakitBawaan: 'Tidak ada',
      statusKunjungan: 'Pasien Baru',
    ),
  ];

  PasienModel? _pasienTerpilih;

  bool _cocokDenganPencarian(PasienModel pasien, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;

    final gabunganData = [
      pasien.noRekamMedis.toLowerCase(),
      pasien.namaPasien.toLowerCase(),
      pasien.nik.toLowerCase(),
      pasien.alamat.toLowerCase(),
      pasien.noTelepon.toLowerCase(),
    ].join(' ');

    if (gabunganData.contains(q)) return true;

    // Toleransi sederhana bila ada salah ketik 1-2 huruf pada nama atau alamat
    final namaTanpaVokal = pasien.namaPasien
        .toLowerCase()
        .replaceAll(RegExp(r'[aiueo]'), '');
    final queryTanpaVokal = q.replaceAll(RegExp(r'[aiueo]'), '');
    if (queryTanpaVokal.length >= 2 &&
        namaTanpaVokal.contains(queryTanpaVokal)) {
      return true;
    }

    return false;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasilFilter = _daftarPasien
        .where((p) => _cocokDenganPencarian(p, _searchController.text))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contoh Screen — Daftar & Pencarian Pasien'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText:
                    'Cari nama, No. RM, NIK, alamat, atau no HP (tetap bisa meski agak typo)...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Card(
                      child: ListView.separated(
                        itemCount: hasilFilter.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final pasien = hasilFilter[index];
                          final terpilih =
                              _pasienTerpilih?.noRekamMedis ==
                              pasien.noRekamMedis;

                          return ListTile(
                            selected: terpilih,
                            title: Text(
                              '${pasien.namaPasien} (${pasien.noRekamMedis})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'NIK: ${pasien.nik} • ${pasien.alamat}',
                            ),
                            trailing: Chip(label: Text(pasien.statusKunjungan)),
                            onTap: () {
                              setState(() {
                                _pasienTerpilih = pasien;
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: _pasienTerpilih == null
                            ? const Center(
                                child: Text(
                                  'Klik salah satu pasien di kiri untuk melihat detail.',
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _pasienTerpilih!.namaPasien,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text('No. RM: ${_pasienTerpilih!.noRekamMedis}'),
                                  Text('NIK: ${_pasienTerpilih!.nik}'),
                                  Text(
                                    'Umur / JK: ${_pasienTerpilih!.umur} th / ${_pasienTerpilih!.jenisKelamin}',
                                  ),
                                  Text('No. HP: ${_pasienTerpilih!.noTelepon}'),
                                  Text('Alamat: ${_pasienTerpilih!.alamat}'),
                                  const Divider(height: 24),
                                  Text(
                                    'Alergi: ${_pasienTerpilih!.riwayatAlergi}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Penyakit Bawaan: ${_pasienTerpilih!.penyakitBawaan}',
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}