import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReceiptPrinter {
  static Future<void> printMaintenanceReceipt({
    required int orderId,
    required String selectedBrand,
    required String selectedModel,
    required String selectedProblem,
    required String owner,
    required String ownerPhone,
    required String nowtime,
    required String expectedDate,
    required double price,
    required double deposit,
    required double remaining,
    required String notes,
    required String? terms,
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
                pw.Text(
                  "سمارت لخدمات الموبايل",
                  style: pw.TextStyle(font: font, fontSize: 14),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  "الشرقية - فاقوس - الروضة بجوار كوبري الحاجر",
                  style: pw.TextStyle(font: font, fontSize: 9),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  "01111567511",
                  style: pw.TextStyle(font: font, fontSize: 9),
                ),

                pw.SizedBox(height: 6),
                pw.Divider(),

                pw.Text(
                  "إيصال استلام جهاز",
                  style: pw.TextStyle(font: font, fontSize: 11),
                ),

                pw.Divider(),

                _row("الاسم", owner, font),
                _row("الهاتف", ownerPhone, font),
                _row("الجهاز", "$selectedBrand $selectedModel", font),
                _row("العطل", selectedProblem, font),

                pw.Divider(borderStyle: pw.BorderStyle.dashed),

                _row("تاريخ الاستلام", nowtime, font),
                _row("تاريخ التسليم", expectedDate, font),

                pw.Divider(borderStyle: pw.BorderStyle.dashed),

                _row(
                  "التكلفة",
                  "${price.toStringAsFixed(2)} ج.م",
                  font,
                  bold: true,
                ),
                _row(
                  "العربون",
                  "${deposit.toStringAsFixed(2)} ج.م",
                  font,
                  bold: true,
                ),
                _row(
                  "المتبقي",
                  "${remaining.toStringAsFixed(2)} ج.م",
                  font,
                  bold: true,
                ),

                if (notes.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(
                    "ملاحظات: $notes",
                    style: pw.TextStyle(font: font, fontSize: 9),
                    textAlign: pw.TextAlign.center,
                  ),
                ],

                pw.SizedBox(height: 8),
                pw.Divider(),

                pw.Text(
                  "الشروط والأحكام",
                  style: pw.TextStyle(font: font, fontSize: 9),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  (terms == null || terms.trim().isEmpty)
                      ? "• الإيصال شرط الاستلام | لا نتحمل الكسر أو الشرخ\n"
                            "• ضمان 14 يوم (بدون سوفت) | يسقط الحق بعد 30 يوم"
                      : terms,
                  style: pw.TextStyle(font: font, fontSize: 7.5),
                  textAlign: pw.TextAlign.center,
                ),

                pw.SizedBox(height: 4),

                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "رقم الطلب: R$orderId",
                          style: pw.TextStyle(font: font, fontSize: 8),
                        ),
                        pw.Text(
                          "طباعة: $nowtime",
                          style: pw.TextStyle(font: font, fontSize: 6),
                        ),
                      ],
                    ),
                    pw.BarcodeWidget(
                      barcode: pw.Barcode.code128(),
                      data: "R$orderId",
                      width: 60,
                      height: 25,
                      drawText: false,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    // ================= الطباعة على طابعة محددة =================
    final printers = await Printing.listPrinters();

    final printer = printers.firstWhere(
      (p) => p.name.toLowerCase().contains('xp-80c'),
    );

    await Printing.directPrintPdf(
      printer: printer,
      onLayout: (format) async => pdf.save(),
      format: PdfPageFormat.roll80,
    );
  }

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
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}






















 // اخر تظبيط



/* 


import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReceiptPrinter {
  static Future<void> printMaintenanceReceipt({
    required int orderId,
    required String selectedBrand,
    required String selectedModel,
    required String selectedProblem,
    required String owner,
    required String ownerPhone,
    required String nowtime,
    required String expectedDate,
    required double price,
    required double deposit,
    required double remaining,
    required String notes,
    required String? terms,
  }) async {
    final pdf = pw.Document();

    // استخدام خط يدعم العربية
    final font = await PdfGoogleFonts.cairoSemiBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80.copyWith(
          width: 70 * PdfPageFormat.mm,
          marginLeft: 2 * PdfPageFormat.mm,
          marginTop: 2 * PdfPageFormat.mm,
          marginRight: 2 * PdfPageFormat.mm,
          marginBottom: 2 * PdfPageFormat.mm,
        ),
        build: (context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Center(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.SizedBox(height: 5),

                  // ================= ترويسة المحل =================
                  pw.Text(
                    "سمارت لخدمات الموبايل",
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    "الشرقية - فاقوس - الروضة بجوار كوبري الحاجر",
                    style: pw.TextStyle(font: font, fontSize: 8),
                    textAlign: pw.TextAlign.center,
                  ),
                  pw.Text(
                    "01111567511",
                    style: pw.TextStyle(font: font, fontSize: 9),
                  ),

                  pw.SizedBox(height: 5),

                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      vertical: 2,
                      horizontal: 10,
                    ),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(),
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(4),
                      ),
                      color: PdfColors.grey200,
                    ),
                    child: pw.Text(
                      "إيصال استلام جهاز",
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 5),

                  // ================= جدول بيانات العميل والجهاز =================
                  pw.Table(
                    border: pw.TableBorder.all(
                      width: 0.5,
                      color: PdfColors.black,
                    ),
                    columnWidths: {
                      0: const pw.FlexColumnWidth(2), // مساحة القيمة
                      1: const pw.FlexColumnWidth(1), // مساحة العنوان
                    },
                    children: [
                      _buildTableRow(
                        "رقم الإيصال",
                        "$orderId",
                        font,
                        isBold: true,
                        bgColor: PdfColors.grey100,
                      ),
                      _buildTableRow("الاسم", owner, font),
                      _buildTableRow("الهاتف", ownerPhone, font),
                      _buildTableRow(
                        "الجهاز",
                        "$selectedBrand $selectedModel",
                        font,
                      ),
                      _buildTableRow("العطل", selectedProblem, font),
                      _buildTableRow("الاستلام", nowtime, font),
                      _buildTableRow("التسليم", expectedDate, font),
                    ],
                  ),

                  pw.SizedBox(height: 5),

                  // ================= جدول الحسابات =================
                  pw.Table(
                    border: pw.TableBorder.all(
                      width: 0.5,
                      color: PdfColors.black,
                    ),
                    columnWidths: {
                      0: const pw.FlexColumnWidth(2),
                      1: const pw.FlexColumnWidth(1),
                    },
                    children: [
                      _buildTableRow(
                        "التكلفة",
                        "${price.toStringAsFixed(2)} ج.م",
                        font,
                        isBold: true,
                        bgColor: PdfColors.grey100,
                      ),
                      _buildTableRow(
                        "العربون",
                        "${deposit.toStringAsFixed(2)} ج.م",
                        font,
                        isBold: true,
                      ),
                      _buildTableRow(
                        "المتبقي",
                        "${remaining.toStringAsFixed(2)} ج.م",
                        font,
                        isBold: true,
                        bgColor: PdfColors.grey100,
                      ),
                    ],
                  ),

                  // ================= الملاحظات =================
                  if (notes.trim().isNotEmpty) ...[
                    pw.SizedBox(height: 5),
                    pw.Container(
                      width: double.infinity,
                      padding: const pw.EdgeInsets.all(3),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(
                          width: 0.5,
                          style: pw.BorderStyle.dashed,
                        ),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            "ملاحظات:",
                            style: pw.TextStyle(
                              font: font,
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            notes,
                            style: pw.TextStyle(font: font, fontSize: 8),
                          ),
                        ],
                      ),
                    ),
                  ],

                  pw.SizedBox(height: 5),
                  pw.Divider(thickness: 0.5),

                  // ================= الشروط =================
                  pw.Text(
                    "الشروط والأحكام",
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    (terms == null || terms.trim().isEmpty)
                        ? "• الإيصال شرط الاستلام | لا نتحمل الكسر أو الشرخ\n"
                              "• ضمان 14 يوم (بدون سوفت) | يسقط الحق بعد 30 يوم"
                        : terms,
                    style: pw.TextStyle(font: font, fontSize: 6.5),
                    textAlign: pw.TextAlign.center,
                  ),

                  pw.SizedBox(height: 4),

                  // ================= الباركود والذيل =================
                  pw.Text(
                    "طباعة: $nowtime",
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 6,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // دالة مساعدة لبناء صفوف الجدول بشكل احترافي
  static pw.TableRow _buildTableRow(
    String label,
    String value,
    pw.Font font, {
    bool isBold = false,
    PdfColor? bgColor,
  }) {
    return pw.TableRow(
      decoration: bgColor != null ? pw.BoxDecoration(color: bgColor) : null,
      children: [
        // الخلية اليسرى (القيمة)
        pw.Padding(
          padding: const pw.EdgeInsets.all(3),
          child: pw.Text(
            value,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              font: font,
              fontSize: 9,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ),
        // الخلية اليمنى (العنوان) - في الخلفية الرمادية
        pw.Container(
          color: PdfColors.grey300,
          padding: const pw.EdgeInsets.all(3),
          alignment: pw.Alignment.center,
          child: pw.Text(
            label,
            style: pw.TextStyle(
              font: font,
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

 */