/* import 'dart:io';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pos_system/print/settings_manager.dart';
import 'package:printing/printing.dart';

class ReceiptPrinter {
  static Future<pw.Document> buildMaintenanceDocument({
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
    String? shopNameOverride,
    String? shopAddressOverride,
    String? shopPhoneOverride,
    double? printerWidthOverride,
  }) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.cairoSemiBold();
    final width = printerWidthOverride ?? SettingsManager.printerWidth;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          width * PdfPageFormat.mm,
          double.infinity,
          marginLeft: 4 * PdfPageFormat.mm,
          marginTop: 4 * PdfPageFormat.mm,
          marginRight: 4 * PdfPageFormat.mm,
          marginBottom: 4 * PdfPageFormat.mm,
        ),
        build: (context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // ================= LOGO / NAME =================
                pw.Text(
                  shopNameOverride ?? SettingsManager.shopName,
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  shopAddressOverride ?? SettingsManager.shopAddress,
                  style: pw.TextStyle(font: font, fontSize: 9),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  shopPhoneOverride ?? SettingsManager.shopPhone,
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 8),
                pw.Divider(thickness: 1),
                pw.SizedBox(height: 4),

                // ================= TITLE =================
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 12,
                  ),
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: pw.BorderRadius.all(pw.Radius.circular(2)),
                  ),
                  child: pw.Text(
                    "إيصال استلام صيانة",
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 10),

                // ================= ORDER INFO =================
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "رقم الإيصال: #$orderId",
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      nowtime,
                      style: pw.TextStyle(font: font, fontSize: 8),
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),

                // ================= DETAILS TABLE =================
                _buildModernTable([
                  ["العميل", owner],
                  ["الهاتف", ownerPhone],
                  ["الجهاز", "$selectedBrand $selectedModel"],
                  ["العطل", selectedProblem],
                  ["موعد التسليم", expectedDate],
                ], font),

                pw.SizedBox(height: 12),

                // ================= FINANCIALS =================
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(4),
                    ),
                  ),
                  child: pw.Column(
                    children: [
                      _buildPriceRow(
                        "التكلفة الإجمالية",
                        "$price",
                        font,
                        isTotal: true,
                      ),
                      pw.Divider(
                        height: 0,
                        thickness: 0.5,
                        color: PdfColors.grey400,
                      ),
                      _buildPriceRow("العربون المدفوع", "$deposit", font),
                      pw.Divider(
                        height: 0,
                        thickness: 0.5,
                        color: PdfColors.grey400,
                      ),
                      _buildPriceRow(
                        "المتبقي",
                        "$remaining",
                        font,
                        isHighlight: true,
                      ),
                    ],
                  ),
                ),

                if (notes.isNotEmpty && notes != "-") ...[
                  pw.SizedBox(height: 10),
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      "ملاحظات: $notes",
                      style: pw.TextStyle(font: font, fontSize: 8),
                    ),
                  ),
                ],

                // ================= TERMS =================
                if (terms != null && terms.isNotEmpty) ...[
                  pw.SizedBox(height: 15),
                  pw.Text(
                    "شروط الخدمة",
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(6),
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.grey50,
                      borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
                    ),
                    child: pw.Text(
                      terms,
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 7,
                        lineSpacing: 1.5,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                ],

                pw.SizedBox(height: 20),
                pw.Text(
                  "شكراً لثقتكم بنا",
                  style: pw.TextStyle(font: font, fontSize: 9),
                ),
                pw.SizedBox(height: 10),
              ],
            ),
          );
        },
      ),
    );
    return pdf;
  }

  static pw.Widget _buildModernTable(List<List<String>> data, pw.Font font) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: data.map((row) {
        return pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(
                row[1],
                style: pw.TextStyle(font: font, fontSize: 9),
              ),
            ),
            pw.Container(
              alignment: pw.Alignment.centerLeft,
              padding: const pw.EdgeInsets.all(5),
              color: PdfColors.grey100,
              child: pw.Text(
                row[0],
                style: pw.TextStyle(
                  font: font,
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  static pw.Widget _buildPriceRow(
    String label,
    String value,
    pw.Font font, {
    bool isTotal = false,
    bool isHighlight = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            "$value ${SettingsManager.currency}",
            style: pw.TextStyle(
              font: font,
              fontSize: isHighlight ? 12 : 10,
              fontWeight: (isTotal || isHighlight)
                  ? pw.FontWeight.bold
                  : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            label,
            style: pw.TextStyle(
              font: font,
              fontSize: 10,
              fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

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
    final pdf = await buildMaintenanceDocument(
      orderId: orderId,
      selectedBrand: selectedBrand,
      selectedModel: selectedModel,
      selectedProblem: selectedProblem,
      owner: owner,
      ownerPhone: ownerPhone,
      nowtime: nowtime,
      expectedDate: expectedDate,
      price: price,
      deposit: deposit,
      remaining: remaining,
      notes: notes,
      terms: terms,
    );

    // ================= NEW: حفظ على Desktop =================
    final bytes = await pdf.save();

    final desktopPath = "${Platform.environment['USERPROFILE']}\\Desktop";

    final file = File("$desktopPath\\receipt_R$orderId.pdf");

    await file.writeAsBytes(bytes);

    print("Saved on Desktop: ${file.path}");

    // ================= الطباعة بناءً على إعدادات المستخدم =================
    try {
      if (SettingsManager.printerId.isNotEmpty) {
        final printers = await Printing.listPrinters();
        final selectedPrinter = printers.firstWhere(
          (p) => p.url == SettingsManager.printerId,
          orElse: () => printers.first,
        );

        await Printing.directPrintPdf(
          printer: selectedPrinter,
          onLayout: (format) async => pdf.save(),
          name: "Receipt_#$orderId",
        );
      } else {
        // إذا لم يتم اختيار طابعة، يتم فتح نافذة الطباعة الافتراضية
        await Printing.layoutPdf(
          onLayout: (format) async => pdf.save(),
          name: "Receipt_#$orderId",
        );
      }
    } catch (e) {
      print("Error during printing: $e");
      // في حال فشل الطباعة المباشرة، نقوم بمشاركة الملف كبديل
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: 'receipt_R$orderId.pdf',
      );
    }
  }

  static pw.TableRow _buildTableRow(String label, String value, pw.Font font) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(3),
          child: pw.Text(value, style: pw.TextStyle(font: font)),
        ),
        pw.Container(
          color: PdfColors.grey300,
          padding: const pw.EdgeInsets.all(3),
          child: pw.Text(label, style: pw.TextStyle(font: font)),
        ),
      ],
    );
  }
}
 */

import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pos_system/print/settings_manager.dart';
import 'package:printing/printing.dart';

class ReceiptPrinter {
  static Future<pw.Document> buildMaintenanceDocument({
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
    String? shopNameOverride,
    String? shopAddressOverride,
    String? shopPhoneOverride,
    double? printerWidthOverride,
  }) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.cairoSemiBold();
    final width = printerWidthOverride ?? SettingsManager.printerWidth;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          width * PdfPageFormat.mm,
          double.infinity,
          marginLeft: 2 * PdfPageFormat.mm,
          marginTop: 2 * PdfPageFormat.mm,
          marginRight: 2 * PdfPageFormat.mm,
          marginBottom: 2 * PdfPageFormat.mm,
        ),
        build: (context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.SizedBox(height: 5),
                // ================= ترويسة المحل =================
                pw.Text(
                  shopNameOverride ?? SettingsManager.shopName,
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  shopAddressOverride ?? SettingsManager.shopAddress,
                  style: pw.TextStyle(font: font, fontSize: 8),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  shopPhoneOverride ?? SettingsManager.shopPhone,
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 5),

                // ================= عنوان الإيصال (UI الثاني) =================
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    vertical: 2,
                    horizontal: 10,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 1),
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
                pw.SizedBox(height: 8),

                // ================= الجدول الرئيسي (UI الثاني) =================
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
                      "رقم الإيصال",
                      "#$orderId",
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

                pw.SizedBox(height: 8),

                // ================= جدول الحسابات (UI الثاني) =================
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
                      "${price.toStringAsFixed(2)} ${SettingsManager.currency}",
                      font,
                      isBold: true,
                      bgColor: PdfColors.grey100,
                    ),
                    _buildTableRow(
                      "العربون",
                      "${deposit.toStringAsFixed(2)} ${SettingsManager.currency}",
                      font,
                      isBold: true,
                    ),
                    _buildTableRow(
                      "المتبقي",
                      "${remaining.toStringAsFixed(2)} ${SettingsManager.currency}",
                      font,
                      isBold: true,
                      bgColor: PdfColors.grey100,
                    ),
                  ],
                ),

                // ================= الملاحظات =================
                if (notes.trim().isNotEmpty && notes != "-") ...[
                  pw.SizedBox(height: 8),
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

                pw.SizedBox(height: 8),
                pw.Divider(thickness: 0.5),

                // ================= الشروط والأحكام =================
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
                      ? "• الإيصال شرط الاستلام | لا نتحمل الكسر أو الشرخ\n• ضمان 14 يوم (بدون سوفت) | يسقط الحق بعد 30 يوم"
                      : terms,
                  style: pw.TextStyle(font: font, fontSize: 6.5),
                  textAlign: pw.TextAlign.center,
                ),

                pw.SizedBox(height: 10),
                pw.Text(
                  "شكراً لثقتكم بنا",
                  style: pw.TextStyle(font: font, fontSize: 9),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  "تاريخ الطباعة: $nowtime",
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 6,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    return pdf;
  }

  // الدالة المساعدة لبناء الصفوف (نفس UI الكود الثاني)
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
    final pdf = await buildMaintenanceDocument(
      orderId: orderId,
      selectedBrand: selectedBrand,
      selectedModel: selectedModel,
      selectedProblem: selectedProblem,
      owner: owner,
      ownerPhone: ownerPhone,
      nowtime: nowtime,
      expectedDate: expectedDate,
      price: price,
      deposit: deposit,
      remaining: remaining,
      notes: notes,
      terms: terms,
    );

    // حفظ على Desktop
    try {
      final bytes = await pdf.save();
      final desktopPath = "${Platform.environment['USERPROFILE']}\\Desktop";
      final file = File("$desktopPath\\receipt_R$orderId.pdf");
      await file.writeAsBytes(bytes);
    } catch (e) {
      print("Error saving to desktop: $e");
    }

    // الطباعة
    try {
      if (SettingsManager.printerId.isNotEmpty) {
        final printers = await Printing.listPrinters();
        final selectedPrinter = printers.firstWhere(
          (p) => p.url == SettingsManager.printerId,
          orElse: () => printers.first,
        );

        await Printing.directPrintPdf(
          printer: selectedPrinter,
          onLayout: (format) async => pdf.save(),
          name: "Receipt_#$orderId",
        );
      } else {
        await Printing.layoutPdf(
          onLayout: (format) async => pdf.save(),
          name: "Receipt_#$orderId",
        );
      }
    } catch (e) {
      print("Error during printing: $e");
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: 'receipt_R$orderId.pdf',
      );
    }
  }
}
