import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/models.dart';
import '../security/margly_security.dart';

/// Executive A4 PDF GST Tax Invoice Generator for Margly.
///
/// Uses `Rs.` for currency symbols in PDF Type-1 Helvetica so amounts render crisply
/// across every PDF viewer with zero missing-glyph boxes.
abstract final class MarglyGstInvoicePdf {
  static final PdfColor _royalBlue = PdfColor.fromHex('#0A2463');
  static final PdfColor _midnightSlate = PdfColor.fromHex('#0F172A');
  static final PdfColor _highwayOrange = PdfColor.fromHex('#FF5722');
  static final PdfColor _emeraldDark = PdfColor.fromHex('#059669');
  static final PdfColor _emeraldTint = PdfColor.fromHex('#ECFDF5');
  static final PdfColor _lightSurface = PdfColor.fromHex('#F4F6F9');
  static final PdfColor _border = PdfColor.fromHex('#CBD5E1');
  static final PdfColor _textPrimary = PdfColor.fromHex('#0F172A');
  static final PdfColor _textSecondary = PdfColor.fromHex('#475569');
  static final PdfColor _textMuted = PdfColor.fromHex('#64748B');

  /// Generates a complete A4 (210 x 297 mm) PDF Tax Invoice for [job].
  /// Pass [logoBytes] (e.g. from `margly_logo_horizontal_white.png`) to embed the official logo.
  static Future<Uint8List> buildInvoiceBytes({
    required BreakdownJob job,
    required String customerName,
    required String customerPhone,
    String? customerGstin,
    bool hasFleetPlan = false,
    Uint8List? logoBytes,
    String sellerLegalName = 'Margly Logistics Tech [Entity TBD]',
    String sellerGstin = '[GSTIN - To be confirmed]',
    String sellerAddress = '[Registered Office Address, India - To be confirmed]',
    String sellerEmail = 'support@margly.in',
  }) async {
    final doc = pw.Document(
      title: 'Margly GST Invoice INV-${job.jobCode}',
      author: sellerLegalName,
      subject: 'Tax Invoice for Highway Breakdown Assistance',
    );

    final invoiceNumber = 'INV-${job.jobCode}';
    final issuedDate = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
    final maskedPhone = MarglySecurity.maskPhone(customerPhone);

    // Accurate itemized line figures
    final partsTotal = job.quote?.partsTotal ?? 0;
    final labourTotal = job.quote?.labourTotal ??
        (job.totalAmount - job.inspectionFee - job.emergencyFee - partsTotal)
            .clamp(0, job.totalAmount);
    final serviceInclusive = job.inspectionFee + job.emergencyFee + labourTotal;
    final serviceTaxable = serviceInclusive / 1.18;
    final totalGst = serviceInclusive - serviceTaxable;
    final cgst = totalGst / 2;
    final sgst = totalGst / 2;
    final grandTotal = job.totalAmount > 0
        ? job.totalAmount
        : (serviceInclusive + partsTotal);

    final lineItems = <_InvoiceRow>[
      _InvoiceRow(
        title: 'Base Highway Inspection & Dispatch Service',
        subtitle: 'On-site diagnosis & mechanic dispatch (${job.truckType.label})',
        sacHsn: '998714',
        qty: 1,
        rate: job.inspectionFee,
        amount: job.inspectionFee,
      ),
      if (job.emergencyFee > 0 || hasFleetPlan)
        _InvoiceRow(
          title: 'Emergency / Night SOS Priority Surge',
          subtitle: hasFleetPlan && job.emergencyFee == 0
              ? 'Waived under active Margly Fleet Plan'
              : 'Priority highway response (22:00 - 06:00 IST / SOS)',
          sacHsn: '998714',
          qty: 1,
          rate: job.emergencyFee,
          amount: job.emergencyFee,
        ),
      if (labourTotal > 0)
        _InvoiceRow(
          title: 'On-Site Repair Labour Charges',
          subtitle: 'Issue: ${job.issue.labelEn} (Mechanic service)',
          sacHsn: '998714',
          qty: 1,
          rate: labourTotal,
          amount: labourTotal,
        ),
      if (job.quote != null &&
          job.quote!.items.where((i) => i.type == QuoteItemType.parts).isNotEmpty)
        ...job.quote!.items
            .where((i) => i.type == QuoteItemType.parts)
            .map(
              (item) => _InvoiceRow(
                title: item.title,
                subtitle: 'Spare part (0% Margly platform commission)',
                sacHsn: '870899',
                qty: item.quantity,
                rate: item.unitPrice,
                amount: item.lineTotal,
              ),
            )
      else if (partsTotal > 0)
        _InvoiceRow(
          title: 'Spare Parts Replacement',
          subtitle: 'Itemized parts supplied by partner (0% platform commission)',
          sacHsn: '870899',
          qty: 1,
          rate: partsTotal,
          amount: partsTotal,
        ),
    ];

    pw.ImageProvider? logoImage;
    if (logoBytes != null && logoBytes.isNotEmpty) {
      logoImage = pw.MemoryImage(logoBytes);
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // 1. Full-bleed Executive Royal Blue Header Band
            pw.Container(
              color: _royalBlue,
              padding: const pw.EdgeInsets.fromLTRB(36, 28, 36, 24),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (logoImage != null)
                        pw.Image(logoImage, height: 34, fit: pw.BoxFit.contain)
                      else
                        pw.Text(
                          'MARGLY',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 26,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        'Highway Breakdown Dispatch & Fleet Care',
                        style: const pw.TextStyle(
                          color: PdfColors.grey300,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: pw.BoxDecoration(
                          color: _highwayOrange,
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.Text(
                          'TAX INVOICE',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        'Original for Recipient',
                        style: const pw.TextStyle(
                          color: PdfColors.grey300,
                          fontSize: 8.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Highway Orange Accent Hairline
            pw.Container(height: 4, color: _highwayOrange),

            // Main A4 Body
            pw.Expanded(
              child: pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(36, 22, 36, 20),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    // 2. Seller Details & Invoice Metadata Grid
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          flex: 6,
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _metaHeading('ISSUED BY (SUPPLIER / PLATFORM)'),
                              pw.SizedBox(height: 4),
                              pw.Text(
                                sellerLegalName,
                                style: pw.TextStyle(
                                  fontSize: 12,
                                  fontWeight: pw.FontWeight.bold,
                                  color: _textPrimary,
                                ),
                              ),
                              pw.SizedBox(height: 2),
                              pw.Text(
                                sellerAddress,
                                style: pw.TextStyle(fontSize: 9, color: _textSecondary, lineSpacing: 2),
                              ),
                              pw.SizedBox(height: 2),
                              pw.Text(
                                'GSTIN: $sellerGstin',
                                style: pw.TextStyle(
                                  fontSize: 9,
                                  fontWeight: pw.FontWeight.bold,
                                  color: _royalBlue,
                                ),
                              ),
                              pw.Text(
                                'Email: $sellerEmail  |  NHAI Helpline: 1033',
                                style: pw.TextStyle(fontSize: 8.5, color: _textMuted),
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 24),
                        pw.Expanded(
                          flex: 5,
                          child: pw.Container(
                            padding: const pw.EdgeInsets.all(12),
                            decoration: pw.BoxDecoration(
                              color: _lightSurface,
                              borderRadius: pw.BorderRadius.circular(6),
                              border: pw.Border.all(color: _border, width: 0.7),
                            ),
                            child: pw.Column(
                              children: [
                                _kvRow('Invoice No.', invoiceNumber, boldValue: true),
                                _kvRow('Job Code', job.jobCode),
                                _kvRow('Invoice Date', issuedDate),
                                _kvRow('Place of Supply', 'NH-48 Corridor (India)'),
                                _kvRow(
                                  'Payment Status',
                                  job.isPaid ? 'PAID' : 'PENDING',
                                  valueColor: job.isPaid ? _emeraldDark : _highwayOrange,
                                  boldValue: true,
                                ),
                                _kvRow(
                                  'Payment Mode',
                                  job.paymentMethodLabel(isHi: false),
                                  valueColor: _royalBlue,
                                  boldValue: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    pw.SizedBox(height: 18),

                    // 3. Bill To & Vehicle Breakdown Details Strip
                    pw.Container(
                      padding: const pw.EdgeInsets.all(14),
                      decoration: pw.BoxDecoration(
                        borderRadius: pw.BorderRadius.circular(6),
                        border: pw.Border.all(color: _border, width: 0.8),
                      ),
                      child: pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                _metaHeading('BILLED TO (CUSTOMER)'),
                                pw.SizedBox(height: 4),
                                pw.Text(
                                  customerName,
                                  style: pw.TextStyle(
                                    fontSize: 11,
                                    fontWeight: pw.FontWeight.bold,
                                    color: _textPrimary,
                                  ),
                                ),
                                pw.SizedBox(height: 2),
                                pw.Text(
                                  'Phone: $maskedPhone',
                                  style: pw.TextStyle(fontSize: 9, color: _textSecondary),
                                ),
                                pw.Text(
                                  'GSTIN: ${customerGstin ?? 'Unregistered / Consumer'}',
                                  style: pw.TextStyle(fontSize: 9, color: _textSecondary),
                                ),
                              ],
                            ),
                          ),
                          pw.Container(width: 0.8, height: 48, color: _border, margin: const pw.EdgeInsets.symmetric(horizontal: 16)),
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                _metaHeading('VEHICLE & BREAKDOWN SUMMARY'),
                                pw.SizedBox(height: 4),
                                pw.Text(
                                  '${job.truckRegistration}  |  ${job.truckType.label}',
                                  style: pw.TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: pw.FontWeight.bold,
                                    color: _textPrimary,
                                  ),
                                ),
                                pw.SizedBox(height: 2),
                                pw.Text(
                                  'Issue: ${job.issue.labelEn}',
                                  style: pw.TextStyle(fontSize: 9, color: _textSecondary),
                                ),
                                pw.Text(
                                  'Location: ${job.landmarkText}',
                                  style: pw.TextStyle(fontSize: 8.8, color: _textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    pw.SizedBox(height: 20),

                    // 4. Itemized Tax Invoice Table
                    pw.Table(
                      border: pw.TableBorder(
                        horizontalInside: pw.BorderSide(color: _border, width: 0.6),
                        bottom: pw.BorderSide(color: _royalBlue, width: 1.2),
                      ),
                      columnWidths: const {
                        0: pw.FixedColumnWidth(28),
                        1: pw.FlexColumnWidth(4.6),
                        2: pw.FixedColumnWidth(58),
                        3: pw.FixedColumnWidth(36),
                        4: pw.FixedColumnWidth(68),
                        5: pw.FixedColumnWidth(76),
                      },
                      children: [
                        pw.TableRow(
                          decoration: pw.BoxDecoration(color: _midnightSlate),
                          children: [
                            _th('#', align: pw.TextAlign.center),
                            _th('DESCRIPTION OF SERVICE / PART'),
                            _th('SAC / HSN', align: pw.TextAlign.center),
                            _th('QTY', align: pw.TextAlign.center),
                            _th('RATE (Rs.)', align: pw.TextAlign.right),
                            _th('AMOUNT (Rs.)', align: pw.TextAlign.right),
                          ],
                        ),
                        ...lineItems.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final item = entry.value;
                          return pw.TableRow(
                            decoration: pw.BoxDecoration(
                              color: idx.isOdd ? _lightSurface : PdfColors.white,
                            ),
                            children: [
                              _td('${idx + 1}', align: pw.TextAlign.center),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                                child: pw.Column(
                                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                                  children: [
                                    pw.Text(
                                      item.title,
                                      style: pw.TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: pw.FontWeight.bold,
                                        color: _textPrimary,
                                      ),
                                    ),
                                    pw.SizedBox(height: 1.5),
                                    pw.Text(
                                      item.subtitle,
                                      style: pw.TextStyle(fontSize: 7.8, color: _textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              _td(item.sacHsn, align: pw.TextAlign.center),
                              _td('${item.qty}', align: pw.TextAlign.center),
                              _td(_fmtMoney(item.rate), align: pw.TextAlign.right),
                              _td(_fmtMoney(item.amount), align: pw.TextAlign.right, bold: true),
                            ],
                          );
                        }),
                      ],
                    ),

                    pw.SizedBox(height: 18),

                    // 5. Tax Breakdown Summary & Amount in Words
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          flex: 6,
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Container(
                                width: double.infinity,
                                padding: const pw.EdgeInsets.all(10),
                                decoration: pw.BoxDecoration(
                                  color: _emeraldTint,
                                  borderRadius: pw.BorderRadius.circular(6),
                                  border: pw.Border.all(color: _emeraldDark, width: 0.5),
                                ),
                                child: pw.Column(
                                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                                  children: [
                                    pw.Text(
                                      'AMOUNT IN WORDS',
                                      style: pw.TextStyle(
                                        fontSize: 7.5,
                                        fontWeight: pw.FontWeight.bold,
                                        color: _emeraldDark,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    pw.SizedBox(height: 3),
                                    pw.Text(
                                      _amountInWordsIndian(grandTotal),
                                      style: pw.TextStyle(
                                        fontSize: 9.2,
                                        fontWeight: pw.FontWeight.bold,
                                        color: _textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              pw.SizedBox(height: 12),
                              pw.Text(
                                'DECLARATION & NOTES',
                                style: pw.TextStyle(
                                  fontSize: 7.8,
                                  fontWeight: pw.FontWeight.bold,
                                  color: _textMuted,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              pw.SizedBox(height: 4),
                              pw.Text(
                                '1. Spare parts carry 0% Margly platform commission.\n'
                                '2. 18% GST (CGST 9% + SGST 9%) is included on taxable highway services.\n'
                                '3. Margly acts as a marketplace intermediary (IT Act, 2000 Sec. 79).\n'
                                '4. This is a computer-generated invoice and requires no physical signature.',
                                style: pw.TextStyle(
                                  fontSize: 7.8,
                                  color: _textSecondary,
                                  lineSpacing: 2.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 24),
                        pw.Expanded(
                          flex: 5,
                          child: pw.Container(
                            decoration: pw.BoxDecoration(
                              borderRadius: pw.BorderRadius.circular(6),
                              border: pw.Border.all(color: _border, width: 0.8),
                            ),
                            child: pw.Column(
                              children: [
                                pw.Padding(
                                  padding: const pw.EdgeInsets.fromLTRB(12, 10, 12, 8),
                                  child: pw.Column(
                                    children: [
                                      _kvRow('Spare Parts (0% Comm.)', 'Rs. ${_fmtMoney(partsTotal)}'),
                                      _kvRow('Taxable Service Value', 'Rs. ${serviceTaxable.toStringAsFixed(2)}'),
                                      _kvRow('CGST @ 9%', 'Rs. ${cgst.toStringAsFixed(2)}'),
                                      _kvRow('SGST @ 9%', 'Rs. ${sgst.toStringAsFixed(2)}'),
                                    ],
                                  ),
                                ),
                                pw.Container(
                                  padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: pw.BoxDecoration(
                                    color: _royalBlue,
                                    borderRadius: const pw.BorderRadius.vertical(
                                      bottom: pw.Radius.circular(5),
                                    ),
                                  ),
                                  child: pw.Row(
                                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      pw.Text(
                                        'GRAND TOTAL',
                                        style: pw.TextStyle(
                                          color: PdfColors.white,
                                          fontSize: 10,
                                          fontWeight: pw.FontWeight.bold,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                      pw.Text(
                                        'Rs. ${_fmtMoney(grandTotal)}',
                                        style: pw.TextStyle(
                                          color: PdfColors.white,
                                          fontSize: 13,
                                          fontWeight: pw.FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    pw.Spacer(),

                    // 6. Signatory & Draft Notice
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Expanded(
                          child: pw.Container(
                            padding: const pw.EdgeInsets.all(8),
                            decoration: pw.BoxDecoration(
                              color: _lightSurface,
                              borderRadius: pw.BorderRadius.circular(4),
                            ),
                            child: pw.Text(
                              'DRAFT TEMPLATE: Replace [Entity/GSTIN/Address] placeholders before issuing statutory live GST invoices.',
                              style: pw.TextStyle(fontSize: 7.2, color: _textMuted),
                            ),
                          ),
                        ),
                        pw.SizedBox(width: 24),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Container(width: 140, height: 0.7, color: _textMuted),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              'Authorized Signatory',
                              style: pw.TextStyle(
                                fontSize: 8.5,
                                fontWeight: pw.FontWeight.bold,
                                color: _textPrimary,
                              ),
                            ),
                            pw.Text(
                              'For $sellerLegalName',
                              style: pw.TextStyle(fontSize: 7.5, color: _textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 7. Bottom Footer Bar
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 10),
              decoration: pw.BoxDecoration(
                color: _lightSurface,
                border: pw.Border(top: pw.BorderSide(color: _border, width: 0.6)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Thank you for riding with Margly  |  margly.in  |  Emergency: NHAI 1033',
                    style: pw.TextStyle(fontSize: 8, color: _textSecondary),
                  ),
                  pw.Text(
                    'Page 1 of 1',
                    style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: _royalBlue),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return doc.save();
  }

  /// Convenience helper: loads the bundled Margly horizontal logo and triggers
  /// platform-native A4 PDF download/share (works on Android, iOS, Web & Desktop).
  static Future<void> downloadOrShareInvoice({
    required BreakdownJob job,
    required String customerName,
    required String customerPhone,
    bool hasFleetPlan = false,
    String logoAssetPath = 'assets/images/margly_logo_horizontal_white.png',
  }) async {
    Uint8List? logoBytes;
    try {
      final bd = await rootBundle.load(logoAssetPath);
      logoBytes = bd.buffer.asUint8List();
    } catch (_) {
      logoBytes = null;
    }

    final bytes = await buildInvoiceBytes(
      job: job,
      customerName: customerName,
      customerPhone: customerPhone,
      hasFleetPlan: hasFleetPlan,
      logoBytes: logoBytes,
    );

    await Printing.sharePdf(
      bytes: bytes,
      filename: 'Margly_GST_Invoice_${job.jobCode}.pdf',
    );
  }

  /// Convenience helper to open native Print / Save-as-PDF preview dialog.
  static Future<void> printInvoice({
    required BreakdownJob job,
    required String customerName,
    required String customerPhone,
    bool hasFleetPlan = false,
    String logoAssetPath = 'assets/images/margly_logo_horizontal_white.png',
  }) async {
    Uint8List? logoBytes;
    try {
      final bd = await rootBundle.load(logoAssetPath);
      logoBytes = bd.buffer.asUint8List();
    } catch (_) {
      logoBytes = null;
    }

    await Printing.layoutPdf(
      name: 'Margly_GST_Invoice_${job.jobCode}',
      format: PdfPageFormat.a4,
      onLayout: (_) => buildInvoiceBytes(
        job: job,
        customerName: customerName,
        customerPhone: customerPhone,
        hasFleetPlan: hasFleetPlan,
        logoBytes: logoBytes,
      ),
    );
  }

  static pw.Widget _metaHeading(String text) => pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 7.4,
          fontWeight: pw.FontWeight.bold,
          color: _textMuted,
          letterSpacing: 0.7,
        ),
      );

  static pw.Widget _th(String text, {pw.TextAlign align = pw.TextAlign.left}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: pw.Text(
          text,
          textAlign: align,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 7.6,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 0.4,
          ),
        ),
      );

  static pw.Widget _td(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
    bool bold = false,
  }) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        child: pw.Text(
          text,
          textAlign: align,
          style: pw.TextStyle(
            color: _textPrimary,
            fontSize: 9,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      );

  static pw.Widget _kvRow(
    String label,
    String value, {
    bool boldValue = false,
    PdfColor? valueColor,
  }) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2.2),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(fontSize: 8.2, color: _textSecondary),
            ),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: boldValue ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: valueColor ?? _textPrimary,
              ),
            ),
          ],
        ),
      );

  static String _fmtMoney(int amount) => NumberFormat('#,##,##0', 'en_IN').format(amount);

  static String _amountInWordsIndian(int n) {
    if (n <= 0) return 'Rupees Zero Only';
    const ones = [
      '', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine',
      'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen',
      'Seventeen', 'Eighteen', 'Nineteen',
    ];
    const tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];

    String twoDigits(int v) {
      if (v < 20) return ones[v];
      final t = tens[v ~/ 10];
      final o = ones[v % 10];
      return o.isEmpty ? t : '$t $o';
    }

    String threeDigits(int v) {
      final h = v ~/ 100;
      final rem = v % 100;
      final parts = <String>[];
      if (h > 0) parts.add('${ones[h]} Hundred');
      if (rem > 0) parts.add(twoDigits(rem));
      return parts.join(' ');
    }

    final parts = <String>[];
    var rem = n;
    if (rem >= 10000000) {
      parts.add('${threeDigits(rem ~/ 10000000)} Crore');
      rem %= 10000000;
    }
    if (rem >= 100000) {
      parts.add('${twoDigits(rem ~/ 100000)} Lakh');
      rem %= 100000;
    }
    if (rem >= 1000) {
      parts.add('${twoDigits(rem ~/ 1000)} Thousand');
      rem %= 1000;
    }
    if (rem > 0) {
      parts.add(threeDigits(rem));
    }

    return 'Rupees ${parts.join(' ')} Only';
  }
}

class _InvoiceRow {
  final String title;
  final String subtitle;
  final String sacHsn;
  final int qty;
  final int rate;
  final int amount;

  const _InvoiceRow({
    required this.title,
    required this.subtitle,
    required this.sacHsn,
    required this.qty,
    required this.rate,
    required this.amount,
  });
}
