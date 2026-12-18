import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'invoice_detail_page.dart';
import 'invoice_form_page.dart';
import 'models.dart';
import 'repo.dart';
import 'reports_page.dart';
import 'settings_page.dart';

class InvoicesPage extends ConsumerStatefulWidget {
  const InvoicesPage({super.key});

  @override
  ConsumerState<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends ConsumerState<InvoicesPage> {
  String _query = '';
  int _filter = 0; // 0 = all, 1 = unpaid, 2 = paid

  List<Invoice> _visible(List<Invoice> all) {
    final q = _query.trim().toLowerCase();
    return all.where((inv) {
      final matchesQuery = q.isEmpty ||
          inv.customerName.toLowerCase().contains(q) ||
          inv.number.toLowerCase().contains(q);
      final matchesFilter = _filter == 0 ||
          (_filter == 1 && !inv.paid) ||
          (_filter == 2 && inv.paid);
      return matchesQuery && matchesFilter;
    }).toList();
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
  @override
  Widget build(BuildContext context) {
    final async = ref.watch(invoicesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('فواتيري',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: () => _open(const ReportsPage()),
            icon: const Icon(Icons.bar_chart),
          ),
          IconButton(
            onPressed: () => _open(const SettingsPage()),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('مش قادر أجيب الفواتير: $e')),
        data: (invoices) {
          final unpaid = invoices
              .where((i) => !i.paid)
              .fold<double>(0, (s, i) => s + i.total);
          final visible = _visible(invoices);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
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
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        hintText: 'ابحث باسم العميل أو رقم الفاتورة',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _chip('الكل', 0),
                        const SizedBox(width: 8),
                        _chip('غير مدفوعة', 1),
                        const SizedBox(width: 8),
                        _chip('مدفوعة', 2),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text('مفيش فواتير مطابقة'),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final inv = visible[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                onTap: () =>
                                    _open(InvoiceDetailPage(invoice: inv)),
                                title: Text(
                                    '${inv.number} · ${inv.customerName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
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
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(const InvoiceFormPage()),
        icon: const Icon(Icons.add),
        label: const Text('فاتورة جديدة'),
      ),
    );
  }

  Widget _chip(String label, int value) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      onSelected: (_) => setState(() => _filter = value),
    );
  }
}


