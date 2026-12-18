import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'repo.dart';

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int d) => setState(
      () => _month = DateTime(_month.year, _month.month + d));

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(invoicesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('التقارير')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (invoices) {
          final month = invoices
              .where((i) =>
                  i.date.year == _month.year && i.date.month == _month.month)
              .toList();
          final total = month.fold<double>(0, (s, i) => s + i.total);
          final paid =
              month.where((i) => i.paid).fold<double>(0, (s, i) => s + i.total);
          final vat = month.fold<double>(0, (s, i) => s + i.vat);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  IconButton(
                      onPressed: () => _shift(-1),
                      icon: const Icon(Icons.chevron_right)),
                  Expanded(
                    child: Text(
                      '${_month.month}/${_month.year}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                      onPressed: () => _shift(1),
                      icon: const Icon(Icons.chevron_left)),
                ],
              ),
              const SizedBox(height: 12),
              _card('إجمالي الشهر', total, Colors.teal),
              _card('مدفوع', paid, Colors.green),
              _card('غير مدفوع', total - paid, Colors.orange),
              _card('الضريبة', vat, Colors.blueGrey),
              const SizedBox(height: 8),
              Center(child: Text('عدد الفواتير: ${month.length}')),
            ],
          );
        },
      ),
    );
  }

  Widget _card(String label, double value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Text(value.toStringAsFixed(2),
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      ),
    );
  }
}