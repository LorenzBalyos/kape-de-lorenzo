import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data.dart';
import '../theme.dart';
import '../widgets/receipt.dart' show StoreInfo;

/// Builds the sales invoice as a real PDF on 80 mm thermal-receipt paper
/// (the width used by cashier printers). It can be printed or saved.
Future<Uint8List> buildReceiptPdf(Order order) async {
  final regular =
      pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Regular.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Bold.ttf'));

  final doc = pw.Document(
    title: 'Sales Invoice ${order.invoiceLabel}',
    author: StoreInfo.company,
    creator: 'Kape De Lorenzo App',
    theme: pw.ThemeData.withFont(base: regular, bold: bold),
  );

  const ink = PdfColor.fromInt(0xFF222222);
  const grey = PdfColor.fromInt(0xFF666666);
  final small = pw.TextStyle(fontSize: 7.5, color: ink);
  final body = pw.TextStyle(fontSize: 8.5, color: ink);
  final strong = body.copyWith(fontWeight: pw.FontWeight.bold);

  String two(int n) => n.toString().padLeft(2, '0');
  final t = order.time;
  final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final date = '${two(t.month)}/${two(t.day)}/${t.year}';
  final time = '${two(hour12)}:${two(t.minute)} ${t.hour < 12 ? 'AM' : 'PM'}';

  pw.Widget center(String s, [pw.TextStyle? style]) =>
      pw.Text(s, textAlign: pw.TextAlign.center, style: style ?? small);
  pw.Widget row(String left, String right, [pw.TextStyle? style]) => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(flex: 3, child: pw.Text(left, style: style ?? body)),
          pw.SizedBox(width: 6),
          pw.Flexible(
            flex: 2,
            child: pw.Text(right,
                textAlign: pw.TextAlign.right, style: style ?? body),
          ),
        ],
      );
  pw.Widget dashes() => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 5),
        child: pw.Divider(
          height: 1,
          thickness: 0.6,
          color: grey,
          borderStyle: pw.BorderStyle.dashed,
        ),
      );
  String orBlank(String s) => s.trim().isEmpty ? '____________________' : s;

  doc.addPage(
    pw.Page(
      // roll80 has unlimited height: the page grows to fit the receipt.
      pageFormat: PdfPageFormat.roll80,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          center(StoreInfo.name,
              pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold, letterSpacing: 1.5)),
          pw.SizedBox(height: 3),
          center(StoreInfo.company),
          center(StoreInfo.address1),
          center(StoreInfo.address2),
          center(StoreInfo.tin),
          center(StoreInfo.min),
          center(StoreInfo.serial),
          dashes(),
          center('SALES INVOICE',
              pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, letterSpacing: 1)),
          pw.SizedBox(height: 3),
          row('SI No.: ${order.invoiceLabel}', 'Order #${order.number}'),
          row('Date: $date', time),
          row('Cashier: Mobile App', order.type.label.toUpperCase()),
          dashes(),
          for (final line in order.lines) ...[
            row('${line.qty} x ${line.item.name}', money(line.total)),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 12, bottom: 2),
              child: pw.Text(
                '${line.details}\n@ ${money(line.unitPrice)}',
                style: small.copyWith(color: grey),
              ),
            ),
          ],
          if (order.packaging > 0) row('Take-out packaging', money(order.packaging)),
          if (order.deliveryFee > 0) row('Delivery fee', money(order.deliveryFee)),
          dashes(),
          row('Total Items: ${order.itemCount}', ''),
          row('Subtotal', money(order.total)),
          row('Less: SC/PWD Discount', '0.00'),
          pw.SizedBox(height: 3),
          row('TOTAL AMOUNT DUE', '₱${money(order.total)}',
              strong.copyWith(fontSize: 11)),
          pw.SizedBox(height: 3),
          row(order.payment.label.toUpperCase(), money(order.total)),
          if (order.payment == PaymentMethod.qr)
            row('Ref. No.', order.qrReference),
          row('CHANGE', '0.00'),
          dashes(),
          row('VATable Sales', money(order.vatableSales)),
          row('VAT Amount (12%)', money(order.vat)),
          row('VAT-Exempt Sales', '0.00'),
          row('Zero-Rated Sales', '0.00'),
          dashes(),
          row('Customer Name:', orBlank(order.delivery?.name ?? ''), small),
          if (order.delivery != null)
            row('Mobile No.:', order.delivery!.phone, small),
          row('Address:', orBlank(order.delivery?.address ?? ''), small),
          row('TIN:', orBlank(''), small),
          pw.SizedBox(height: 10),
          // Real, scannable Code 128 barcode of the invoice number.
          pw.Center(
            child: pw.BarcodeWidget(
              barcode: pw.Barcode.code128(),
              data: 'SI${order.invoiceLabel}',
              width: 150,
              height: 34,
              textStyle: small,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.BarcodeWidget(
              barcode: pw.Barcode.qrCode(),
              data: 'KAPE DE LORENZO|SI ${order.invoiceLabel}|'
                  '$date $time|TOTAL ${money(order.total)}|VAT ${money(order.vat)}',
              width: 62,
              height: 62,
            ),
          ),
          pw.SizedBox(height: 8),
          center('THIS SERVES AS YOUR SALES INVOICE', strong),
          center(StoreInfo.permit, small.copyWith(fontSize: 6.5)),
          pw.SizedBox(height: 4),
          center('Salamat po! Come again.', strong),
        ],
      ),
    ),
  );

  return doc.save();
}

/// File name used when saving or sharing.
String receiptFileName(Order order) =>
    'KapeDeLorenzo-SI-${order.invoiceLabel}.pdf';
