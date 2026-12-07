import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfPrintService {
  // 1. Cetak / Preview Surat Rujukan
  Future<void> printReferralLetter({
    required String namaPasien,
    required String umur,
    required String jenisKelamin,
    required String noRm,
    required String diagnosisAwal,
    required String catatanMedis,
    required String rumahSakitTujuan,
    required String namaDokter,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Kop Surat Fasyankes
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'PRAKTIK MANDIRI DR. IRWAN',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Jl. Kesehatan No. 10, Telp: (021) 555789',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Divider(thickness: 2),
                    ],
                  ),
                ),
                pw.SizedBox(height: 16),

                // Judul Surat
                pw.Center(
                  child: pw.Text(
                    'SURAT RUJUKAN MEDIS',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      decoration: pw.TextDecoration.underline,
                    ),
                  ),
                ),
                pw.SizedBox(height: 24),

                // Kepada Yth
                pw.Text('Kepada Yth.'),
                pw.Text(
                  'Sejawat Dokter / Spesialis di Rumah Sakit $rumahSakitTujuan',
                ),
                pw.SizedBox(height: 16),

                pw.Text(
                  'Mohon pemeriksaan dan penanganan lebih lanjut terhadap pasien:',
                ),
                pw.SizedBox(height: 8),

                // Data Pasien
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('No. Rekam Medis : $noRm'),
                      pw.Text('Nama Pasien    : $namaPasien'),
                      pw.Text('Umur / J.K.    : $umur tahun / $jenisKelamin'),
                      pw.Text('Diagnosis Awal : $diagnosisAwal'),
                      pw.Text('Anamnesa/Pemeriksaan: $catatanMedis'),
                    ],
                  ),
                ),
                pw.SizedBox(height: 16),
                pw.Text(
                  'Demikian atas bantuan dan kerjasamanya, diucapkan terima kasih.',
                ),

                pw.Spacer(),

                // Tanda Tangan Dokter
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      children: [
                        pw.Text('Salam sejawat,'),
                        pw.SizedBox(height: 40),
                        pw.Text(
                          'dr. Irwan',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text(
                          'SIP: 446/123/SDK/2023',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    // Tampilkan jendela print preview
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // 2. Cetak / Preview Surat Keterangan Sakit
  Future<void> printSickLeaveLetter({
    required String namaPasien,
    required String pekerjaan,
    required int jumlahHari,
    required String tanggalMulai,
    required String tanggalSelesai,
    required String namaDokter,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5, // Ukuran A5 untuk surat keterangan
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(16),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'SURAT KETERANGAN SAKIT',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Fasyankes Praktik Mandiri dr. Irwan',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Divider(),
                    ],
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Text('Yang bertanda tangan di bawah ini menerangkan bahwa:'),
                pw.SizedBox(height: 8),
                pw.Text('Nama : $namaPasien'),
                pw.Text('Pekerjaan : $pekerjaan'),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Mengingat kondisi kesehatannya, pasien tersebut memerlukan istirahat selama $jumlahHari hari, terhitung mulai tanggal $tanggalMulai sampai dengan $tanggalSelesai.',
                ),
                pw.SizedBox(height: 16),
                pw.Text(
                  'Demikian surat keterangan ini dibuat untuk dipergunakan sebagaimana mestinya.',
                ),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      children: [
                        pw.Text('Dokter Pemeriksa,'),
                        pw.SizedBox(height: 35),
                        pw.Text(
                          namaDokter,
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}
