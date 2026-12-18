import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'invoice_detail_page.dart';
import 'invoice_form_page.dart';
import 'repo.dart';
import 'reports_page.dart';

class InvoicesPage extends ConsumerWidget {
  const InvoicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(invoicesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('فواتيري',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportsPage()),
            ),
            icon: const Icon(Icons.bar_chart),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('مش قادر أجيب الفواتير: $e')),
        data: (invoices) {
          if (invoices.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('مفيش فواتير لسه. اضغط + عشان تعمل أول فاتورة.'),
              ),
            );
          }
          final unpaid = invoices
              .where((i) => !i.paid)
              .fold<double>(0, (s, i) => s + i.total);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Expanded(child: Text('لسه متحصّلش')),
                      Text(unpaid.toStringAsFixed(2),
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.orange.shade800)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...invoices.map((inv) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                InvoiceDetailPage(invoice: inv),
                          ),
                        ),
                        title: Text('${inv.number} · ${inv.customerName}',
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                            '${inv.date.day}/${inv.date.month}/${inv.date.year} · ${inv.lines.length} بند',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(inv.total.toStringAsFixed(2),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(inv.paid ? 'مدفوعة' : 'غير مدفوعة',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: inv.paid
                                        ? Colors.green
                                        : Colors.orange)),
                          ],
                        ),
                      ),
                    ),
                  )),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const InvoiceFormPage()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('فاتورة جديدة'),
      ),
    );
  }
}

