import 'package:flutter/material.dart';

class AllergyAlertBanner extends StatelessWidget {
  final String riwayatAlergi;

  const AllergyAlertBanner({
    Key? key,
    required this.riwayatAlergi,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Jika tidak ada riwayat alergi atau bernilai 'Tidak ada', jangan tampilkan banner
    if (riwayatAlergi.isEmpty || riwayatAlergi.toLowerCase() == 'tidak ada') {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade300, width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red.shade700, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PERINGATAN: RIWAYAT ALERGI PASIEN',
                  style: TextStyle(
                    color: Color(0xFF991B1B),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  riwayatAlergi,
                  style: TextStyle(
                    color: Colors.red.shade900,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}