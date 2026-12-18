import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'invoice_pdf.dart';
import 'models.dart';
import 'repo.dart';

class InvoiceDetailPage extends ConsumerWidget {
  const InvoiceDetailPage({super.key, required this.invoice});
  final Invoice invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inv = invoice;
    const bizName = '';
    final pdfKey = GlobalKey();
    final date = '${inv.date.day}/${inv.date.month}/${inv.date.year}';
    return Scaffold(
      appBar: AppBar(
        title: Text(inv.number),
        actions: [
          IconButton(
            onPressed: () => shareInvoicePdf(pdfKey, inv),
            icon: const Icon(Icons.picture_as_pdf),
          ),
        ],
      ),
      body: RepaintBoundary(
        key: pdfKey,
        child: Container(
          color: Colors.white,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (bizName.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(bizName,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text(inv.customerName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(date),
                      const SizedBox(height: 4),
                      Text(inv.paid ? 'مدفوعة' : 'غير مدفوعة',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: inv.paid ? Colors.green : Colors.orange)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...inv.lines.map((l) => Card(
                    child: ListTile(
                       title: Text(l.description,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle:
                          Text('${l.qty} × ${l.unitPrice.toStringAsFixed(2)}'),
                      trailing: Text(l.total.toStringAsFixed(2),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  )),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    _row('المجموع', inv.subtotal),
                    _row('الضريبة', inv.vat),
                    const Divider(),
                    _row('الإجمالي', inv.total, bold: true),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    await ref
                        .read(invoiceRepoProvider)
                        .setPaid(inv.id, !inv.paid);
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: Icon(inv.paid ? Icons.undo : Icons.check),
                  label: Text(inv.paid ? 'غير مدفوعة' : 'مدفوعة'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _confirmDelete(context, ref, inv),
                child: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Invoice inv) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('حذف الفاتورة؟'),
        content: Text('هتتشال خالص: ${inv.number}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('احذف')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(invoiceRepoProvider).delete(inv.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  Widget _row(String label, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(label)),
        Text(value.toStringAsFixed(2),
            style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                fontSize: bold ? 18 : 14)),
      ]),
    );
  }
}

