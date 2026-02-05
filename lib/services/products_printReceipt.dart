import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class InvoicePrinter {
  static Future<void> printInvoice({
    required int invoiceId,
    required String invoiceDate,
    required String customerName,
    required List<Map<String, dynamic>> items,
    required double total,
    required double paid,
    required double remaining,
  }) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.cairoBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80.copyWith(
          width: 80 * PdfPageFormat.mm,
          marginLeft: 4 * PdfPageFormat.mm,
          marginRight: 4 * PdfPageFormat.mm,
          marginTop: 4 * PdfPageFormat.mm,
          marginBottom: 6 * PdfPageFormat.mm,
        ),
        build: (context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // ================= Header =================
                pw.Text(
                  "سمارت لخدمات الموبايل",
                  style: pw.TextStyle(font: font, fontSize: 14),
                ),
                pw.Text(
                  "01111567511",
                  style: pw.TextStyle(font: font, fontSize: 9),
                ),

                pw.SizedBox(height: 6),
                pw.Divider(),

                pw.Text(
                  "فاتورة بيع",
                  style: pw.TextStyle(font: font, fontSize: 11),
                ),

                pw.Divider(),

                _row("رقم الفاتورة", invoiceId.toString(), font),
                _row("التاريخ", invoiceDate, font),
                _row("العميل", customerName, font),

                pw.Divider(borderStyle: pw.BorderStyle.dashed),

                // ================= Items Table =================
                pw.Table(
                  border: pw.TableBorder(
                    horizontalInside: pw.BorderSide(width: 0.5),
                    bottom: pw.BorderSide(width: 0.5),
                    top: pw.BorderSide(width: 0.5),
                  ),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(3), // الصنف
                    1: const pw.FlexColumnWidth(1), // الكمية
                    2: const pw.FlexColumnWidth(2), // السعر
                    3: const pw.FlexColumnWidth(2), // الإجمالي
                  },
                  children: [
                    // ===== Header Row =====
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(),
                      children: [
                        _tableHeader("الصنف", font),
                        _tableHeader("ك", font),
                        _tableHeader("السعر", font),
                        _tableHeader("الإجمالي", font),
                      ],
                    ),

                    // ===== Items =====
                    ...items.map((item) {
                      return pw.TableRow(
                        children: [
                          _tableCell(item['product'].toString(), font),
                          _tableCell(item['quantity'].toString(), font),
                          _tableCell(item['price'].toString(), font),
                          _tableCell(item['total'].toString(), font),
                        ],
                      );
                    }).toList(),
                  ],
                ),

                pw.Divider(borderStyle: pw.BorderStyle.dashed),

                // ================= Totals =================
                _row("الإجمالي", "$total ج.م", font, bold: true),
                _row("المدفوع", "$paid ج.م", font, bold: true),
                _row("المتبقي", "$remaining ج.م", font, bold: true),

                pw.SizedBox(height: 6),
                pw.Divider(),

                // ================= Barcode =================
                pw.BarcodeWidget(
                  barcode: pw.Barcode.code128(),
                  data: invoiceId.toString(),
                  width: 60,
                  height: 25,
                  drawText: false,
                ),

                pw.SizedBox(height: 4),
                pw.Text(
                  "شكراً لزيارتكم",
                  style: pw.TextStyle(font: font, fontSize: 8),
                ),
              ],
            ),
          );
        },
      ),
    );

    // ================= Direct Print =================
    final printers = await Printing.listPrinters();
    final printer = printers.firstWhere(
      (p) => p.name.toLowerCase().contains('xp-80c'),
      orElse: () => printers.first,
    );

    await Printing.directPrintPdf(
      printer: printer,
      onLayout: (format) async => pdf.save(),
      format: PdfPageFormat.roll80,
    );
  }

  // ================= Helpers =================

  static pw.Widget _row(
    String label,
    String value,
    pw.Font font, {
    bool bold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Text(
        "$label : $value",
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          font: font,
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _tableHeader(String text, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          font: font,
          fontSize: 8.5,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  static pw.Widget _tableCell(String text, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(font: font, fontSize: 8),
      ),
    );
  }
}
