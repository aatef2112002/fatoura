import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'models.dart';

Future<void> shareInvoicePdf(GlobalKey key, Invoice inv) async {
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 3);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(16),
      build: (c) => pw.Center(
        child: pw.Image(pw.MemoryImage(data!.buffer.asUint8List())),
      ),
    ),
  );
  await Printing.sharePdf(
    bytes: await doc.save(),
    filename: '${inv.number}.pdf',
  );
}

