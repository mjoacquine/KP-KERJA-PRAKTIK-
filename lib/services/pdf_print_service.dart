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
    String noSuratRujukan = '',
    String alasanRujukan = '',
    String tanggalRujukan = '',
    String nik = '',
    String alamat = '',
    String unitTujuan = '',
    String dokterTujuan = '',
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(42, 28, 42, 32),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              children: [
                pw.Container(width: 5, height: 48, color: PdfColors.teal700),
                pw.SizedBox(width: 12),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'PRAKTIK MANDIRI dr. Irwan',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blueGrey900,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Surat rujukan pasien',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.blueGrey700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Divider(color: PdfColors.teal700, thickness: 1.5),
          ],
        ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 12),
          padding: const pw.EdgeInsets.only(top: 6),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
            ),
          ),
          child: pw.Text(
            'Surat rujukan • Halaman ${context.pageNumber}',
            style: const pw.TextStyle(
              fontSize: 8,
              color: PdfColors.blueGrey700,
            ),
          ),
        ),
        build: (pw.Context context) => [
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Text(
              'SURAT RUJUKAN',
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blueGrey900,
              ),
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Center(
            child: pw.Text(
              'Nomor: ${noSuratRujukan.isEmpty ? '-' : noSuratRujukan}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Kepada Yth.',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  dokterTujuan.isEmpty
                      ? 'Dokter / unit ${unitTujuan.isEmpty ? 'tujuan' : unitTujuan}'
                      : 'dr. $dokterTujuan',
                ),
                if (unitTujuan.isNotEmpty && dokterTujuan.isNotEmpty)
                  pw.Text('Unit: $unitTujuan'),
                pw.Text(rumahSakitTujuan),
                pw.Text('di tempat'),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Dengan hormat,',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Mohon pemeriksaan dan penanganan lebih lanjut terhadap pasien '
            'berikut sesuai pertimbangan klinis sejawat.',
            textAlign: pw.TextAlign.justify,
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'IDENTITAS PASIEN',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.teal800,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: const {
              0: pw.FixedColumnWidth(118),
              1: pw.FlexColumnWidth(),
            },
            children: [
              _referralIdentityRow('Nama lengkap', namaPasien),
              _referralIdentityRow('No. rekam medis', noRm),
              if (nik.isNotEmpty) _referralIdentityRow('NIK', nik),
              _referralIdentityRow(
                'Umur / jenis kelamin',
                [
                  if (umur.isNotEmpty) '$umur tahun',
                  if (jenisKelamin.isNotEmpty) jenisKelamin,
                ].join(' / '),
              ),
              if (alamat.isNotEmpty) _referralIdentityRow('Alamat', alamat),
            ],
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'RINGKASAN KLINIS',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.teal800,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _referralClinicalRow(
                  'Diagnosis awal',
                  diagnosisAwal,
                  isEmphasized: true,
                ),
                pw.SizedBox(height: 8),
                _referralClinicalRow('Alasan rujukan', alasanRujukan),
                if (catatanMedis.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 8),
                  _referralClinicalRow('Catatan pemeriksaan', catatanMedis),
                ],
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Demikian surat rujukan ini disampaikan. Atas perhatian dan '
            'kerja sama sejawat, kami ucapkan terima kasih.',
            textAlign: pw.TextAlign.justify,
          ),
          pw.SizedBox(height: 24),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 190,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text('Tanggal ${_formatReferralDate(tanggalRujukan)}'),
                  pw.SizedBox(height: 4),
                  pw.Text('Dokter pemeriksa,'),
                  pw.SizedBox(height: 48),
                  pw.Container(
                    width: 170,
                    child: pw.Divider(color: PdfColors.grey700),
                  ),
                  pw.Text(
                    namaDokter,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    // Tampilkan jendela print preview
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  pw.TableRow _referralIdentityRow(String label, String value) {
    final style = const pw.TextStyle(fontSize: 9);
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(label, style: style),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(value.isEmpty ? '-' : value, style: style),
        ),
      ],
    );
  }

  pw.Widget _referralClinicalRow(
    String label,
    String value, {
    bool isEmphasized = false,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blueGrey800,
          ),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          value.isEmpty ? '-' : value,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: isEmphasized
                ? pw.FontWeight.bold
                : pw.FontWeight.normal,
          ),
        ),
      ],
    );
  }

  String _formatReferralDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value.isEmpty ? '-' : value;
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // 2. Cetak / Preview Surat Keterangan Sakit
  Future<void> printSickLeaveLetter({
    required String namaPasien,
    String pekerjaan = '',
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
                if (pekerjaan.isNotEmpty) pw.Text('Pekerjaan : $pekerjaan'),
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
