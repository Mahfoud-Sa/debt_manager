import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:abdoon/features/bills/data/models/bill_model.dart';
import 'package:abdoon/features/settings/data/models/settings_model.dart';
import 'package:intl/intl.dart';
import 'package:arabic_reshaper/arabic_reshaper.dart';
import 'package:bidi/bidi.dart' as bidi;

class PdfService {
  String _shapeArabic(String text) {
    if (text.isEmpty) return text;
    // Reshape for Arabic ligatures
    final reshaper = ArabicReshaper();
    final reshaped = reshaper.reshape(text);
    // Bidi for RTL reordering
    return String.fromCharCodes(bidi.logicalToVisual(reshaped));
  }

  Future<void> generateAndPrintPdf(Bill bill, Settings settings) async {
    final pdf = pw.Document();

    // Load an Arabic font
    final font = await PdfGoogleFonts.cairoRegular();
    final fontBold = await PdfGoogleFonts.cairoBold();

    pw.MemoryImage? logoImage;
    if (settings.logoPath.isNotEmpty && File(settings.logoPath).existsSync()) {
      logoImage = pw.MemoryImage(File(settings.logoPath).readAsBytesSync());
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (pw.Context context) {
          final isArabic = Bidi.detectRtlDirectionality(settings.companyName);
          final textDirection = isArabic
              ? pw.TextDirection.rtl
              : pw.TextDirection.ltr;
          final alignment = isArabic
              ? pw.CrossAxisAlignment.end
              : pw.CrossAxisAlignment.start;

          return pw.Directionality(
            textDirection: textDirection,
            child: pw.Column(
              crossAxisAlignment: alignment,
              children: [
                // Header
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: alignment,
                      children: [
                        pw.Text(
                          _shapeArabic(settings.companyName),
                          textDirection: textDirection,
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          _shapeArabic(settings.companyAddress),
                          textDirection: textDirection,
                        ),
                        pw.Text(
                          settings.phoneNumber,
                          textDirection: pw.TextDirection.ltr,
                        ),
                      ],
                    ),
                    if (logoImage != null)
                      pw.Container(
                        height: 60,
                        width: 60,
                        child: pw.Image(logoImage),
                      ),
                  ],
                ),
                pw.SizedBox(height: 30),
                pw.Text(
                  isArabic ? _shapeArabic('فاتورة') : 'INVOICE',
                  textDirection: textDirection,
                  style: pw.TextStyle(
                    fontSize: 30,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  '${isArabic ? _shapeArabic('اسم الفاتورة') : 'Bill Name'}: ${_shapeArabic(bill.name)}',
                  textDirection: textDirection,
                ),
                pw.Text(
                  '${isArabic ? _shapeArabic('نوع الفاتورة') : 'Bill Type'}: ${isArabic ? _shapeArabic(bill.type.name == 'credit' ? 'دائن' : 'مدين') : bill.type.name}',
                  textDirection: textDirection,
                ),
                pw.Text(
                  '${isArabic ? _shapeArabic('التاريخ') : 'Date'}: ${DateFormat('yyyy-MM-dd HH:mm').format(bill.createdAt)}',
                  textDirection: textDirection,
                ),
                pw.SizedBox(height: 20),

                // Items Table
                pw.TableHelper.fromTextArray(
                  cellAlignment: pw.Alignment.center,
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  headers: [
                    isArabic ? _shapeArabic('السعر') : 'Price',
                    isArabic ? _shapeArabic('الوصف') : 'Description',
                    isArabic ? _shapeArabic('اسم الصنف') : 'Item Name',
                  ].reversed.toList(),
                  data: bill.items
                      .map(
                        (item) => [
                          '\$${item.price.toStringAsFixed(2)}',
                          _shapeArabic(item.description),
                          _shapeArabic(item.name),
                        ].reversed.toList(),
                      )
                      .toList(),
                ),

                pw.SizedBox(height: 20),
                pw.Row(
                  mainAxisAlignment: isArabic
                      ? pw.MainAxisAlignment.start
                      : pw.MainAxisAlignment.end,
                  children: [
                    pw.Text(
                      '${isArabic ? _shapeArabic('السعر الإجمالي') : 'Total Price'}: ',
                      textDirection: textDirection,
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      '\$${bill.totalPrice.toStringAsFixed(2)}',
                      textDirection: pw.TextDirection.ltr,
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue,
                      ),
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
      name: '${bill.name}_bill.pdf',
    );
  }
}
