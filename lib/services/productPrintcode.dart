import 'dart:ffi';
import 'dart:typed_data';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

class ProductLabelPrinter {
  static Future<void> printProductLabel({
    required String productName,
    required String price,
    required String code,
    required int quantity, // 👈 الكمية
  }) async {
    const printerName = "Xprinter XP-370BM";

    const int widthPx = 304;
    const int heightPx = 200;

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(
      recorder,
      ui.Rect.fromLTWH(0, 0, widthPx.toDouble(), heightPx.toDouble()),
    );

    // خلفية بيضاء
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, widthPx.toDouble(), heightPx.toDouble()),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );

    // دالة رسم النصوص (Bold)
    void drawText(
      String text,
      double x,
      double y,
      double fontSize, {
      ui.TextAlign align = ui.TextAlign.right,
    }) {
      final builder = ui.ParagraphBuilder(
        ui.ParagraphStyle(
          textAlign: align,
          textDirection: ui.TextDirection.rtl,
          fontSize: fontSize,
          fontWeight: ui.FontWeight.bold,
        ),
      )..pushStyle(ui.TextStyle(color: const ui.Color(0xFF000000)));

      builder.addText(text);
      final paragraph = builder.build()
        ..layout(ui.ParagraphConstraints(width: widthPx.toDouble() - 20));

      canvas.drawParagraph(paragraph, ui.Offset(x, y));
    }

    // --- بيانات المنتج ---
    drawText("المنتج: $productName", 10, 10, 26);
    drawText("السعر: $price ج", 10, 50, 24);
    drawText("الكود: $code", 10, 90, 22);

    final picture = recorder.endRecording();
    final imgUi = await picture.toImage(widthPx, heightPx);
    final byteData = await imgUi.toByteData(format: ui.ImageByteFormat.rawRgba);
    final Uint8List pixels = byteData!.buffer.asUint8List();

    final int widthBytes = (widthPx + 7) ~/ 8;
    final Uint8List bitmapData = Uint8List(widthBytes * heightPx);

    for (int y = 0; y < heightPx; y++) {
      for (int x = 0; x < widthPx; x++) {
        final int index = (y * widthPx + x) * 4;
        if (pixels[index + 3] > 50) {
          final luminance =
              0.299 * pixels[index] +
              0.587 * pixels[index + 1] +
              0.114 * pixels[index + 2];
          if (luminance < 140) {
            final int bytePos = (y * widthBytes) + (x ~/ 8);
            final int bitPos = 7 - (x % 8);
            bitmapData[bytePos] |= (1 << bitPos);
          }
        }
      }
    }

    for (int i = 0; i < bitmapData.length; i++) {
      bitmapData[i] = ~bitmapData[i];
    }

    final List<int> tspl = [];
    tspl.addAll(utf8.encode("SIZE 38 mm,25 mm\n"));
    tspl.addAll(utf8.encode("GAP 2 mm,0\n"));
    tspl.addAll(utf8.encode("DIRECTION 1\n"));
    tspl.addAll(utf8.encode("CLS\n"));

    tspl.addAll(utf8.encode("BITMAP 0,0,$widthBytes,$heightPx,1,"));
    tspl.addAll(bitmapData);
    tspl.addAll(utf8.encode("\n"));

    // --- الباركود ---
    tspl.addAll(utf8.encode('BARCODE 15,130,"128",45,0,0,2,2,"$code"\n'));

    // ✅ كل نسخة على ورقة مستقلة
    tspl.addAll(utf8.encode("PRINT 1,$quantity\n"));

    _sendToPrinter(printerName, Uint8List.fromList(tspl));
  }

  static void _sendToPrinter(String printerName, Uint8List data) {
    final hPrinter = calloc<HANDLE>();
    final pPrinterName = printerName.toNativeUtf16();

    try {
      if (OpenPrinter(pPrinterName, hPrinter, nullptr) != 0) {
        final docInfo = calloc<DOC_INFO_1>()
          ..ref.pDocName = 'ProductLabel'.toNativeUtf16()
          ..ref.pDatatype = 'RAW'.toNativeUtf16();

        if (StartDocPrinter(hPrinter.value, 1, docInfo.cast()) != 0) {
          StartPagePrinter(hPrinter.value);

          final pcbWritten = calloc<DWORD>();
          final pData = calloc<Uint8>(data.length);
          pData.asTypedList(data.length).setAll(0, data);

          WritePrinter(hPrinter.value, pData.cast(), data.length, pcbWritten);

          EndPagePrinter(hPrinter.value);
          EndDocPrinter(hPrinter.value);

          calloc.free(pData);
          calloc.free(pcbWritten);
        }
        ClosePrinter(hPrinter.value);
      }
    } finally {
      calloc.free(hPrinter);
      calloc.free(pPrinterName);
    }
  }
}
