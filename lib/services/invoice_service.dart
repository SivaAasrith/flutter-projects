import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/order.dart';

class InvoiceService {
  static Future<Uint8List> generateInvoice(Order order) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'SHOPLY',
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#6C63FF'),
                        ),
                      ),
                      pw.Text(
                        'Your Style, Your Way',
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey600,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'INVOICE',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        order.id,
                        style: const pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 30),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 20),

              // Order Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Order Date:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(_formatDate(order.orderDate)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Status:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(order.status.label),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),

              // Delivery Address
              pw.Text('Delivery Address:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text(order.deliveryAddress, style: const pw.TextStyle(color: PdfColors.grey700)),
              pw.SizedBox(height: 30),

              // Items Table
              pw.Text('Order Items', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                columnWidths: {
                  0: const pw.FlexColumnWidth(3),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(1),
                  3: const pw.FlexColumnWidth(1.5),
                },
                children: [
                  // Header Row
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                    children: [
                      _tableCell('Product', isHeader: true),
                      _tableCell('Qty', isHeader: true),
                      _tableCell('Price', isHeader: true),
                      _tableCell('Total', isHeader: true),
                    ],
                  ),
                  // Item Rows
                  ...order.items.map((item) => pw.TableRow(
                    children: [
                      _tableCell('${item.productName}${item.size != null ? ' (${item.size})' : ''}'),
                      _tableCell('${item.quantity}'),
                      _tableCell('₹${item.price}'),
                      _tableCell('₹${item.total}'),
                    ],
                  )),
                ],
              ),
              pw.SizedBox(height: 20),

              // Price Summary
              pw.Container(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    _priceRow('Subtotal', '₹${order.subtotal}'),
                    if (order.discount > 0)
                      _priceRow('Discount${order.couponCode != null ? ' (${order.couponCode})' : ''}', '-₹${order.discount}', isDiscount: true),
                    _priceRow('Delivery', 'FREE'),
                    pw.Divider(color: PdfColors.grey400),
                    _priceRow('Total', '₹${order.total}', isTotal: true),
                  ],
                ),
              ),
              pw.Spacer(),

              // Footer
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Divider(color: PdfColors.grey300),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Thank you for shopping with Shoply!',
                      style: const pw.TextStyle(color: PdfColors.grey600),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'support@shoply.com | www.shoply.com',
                      style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey500),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _tableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: isHeader ? pw.FontWeight.bold : null,
          fontSize: isHeader ? 11 : 10,
        ),
      ),
    );
  }

  static pw.Widget _priceRow(String label, String value, {bool isDiscount = false, bool isTotal = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.SizedBox(
            width: 150,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontWeight: isTotal ? pw.FontWeight.bold : null,
              ),
            ),
          ),
          pw.SizedBox(
            width: 80,
            child: pw.Text(
              value,
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(
                fontWeight: isTotal ? pw.FontWeight.bold : null,
                color: isDiscount ? PdfColors.green700 : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static Future<void> printInvoice(Order order) async {
    final pdfData = await generateInvoice(order);
    await Printing.layoutPdf(onLayout: (_) => pdfData);
  }

  static Future<void> shareInvoice(Order order) async {
    final pdfData = await generateInvoice(order);
    await Printing.sharePdf(bytes: pdfData, filename: 'invoice_${order.id}.pdf');
  }
}
