import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';
import 'repo.dart';

class _LineController {
  final desc = TextEditingController();
  final qty = TextEditingController(text: '1');
  final price = TextEditingController();

  void dispose() {
    desc.dispose();
    qty.dispose();
    price.dispose();
  }
}

class InvoiceFormPage extends ConsumerStatefulWidget {
  const InvoiceFormPage({super.key});

  @override
  ConsumerState<InvoiceFormPage> createState() => _InvoiceFormPageState();
}

class _InvoiceFormPageState extends ConsumerState<InvoiceFormPage> {
  final _customer = TextEditingController();
  final _vat = TextEditingController(text: '14');
  DateTime _date = DateTime.now();
  bool _paid = false;
  bool _saving = false;

   final List<_LineController> _lines = [_LineController()]; 

  @override
  void dispose() {
    _customer.dispose();
    _vat.dispose();
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  double get _vatRate => (double.tryParse(_vat.text) ?? 0) / 100;

  List<InvoiceLine> get _parsedLines => _lines
      .map((l) => InvoiceLine(
            description: l.desc.text.trim(),
            qty: double.tryParse(l.qty.text) ?? 0,
            unitPrice: double.tryParse(l.price.text) ?? 0,
          ))
      .where((l) => l.description.isNotEmpty || l.total > 0)
      .toList();

  double get _subtotal => _parsedLines.fold<double>(0, (s, l) => s + l.total);

  Future<void> _save() async {
    if (_customer.text.trim().isEmpty || _parsedLines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب اسم العميل وبند واحد على الأقل')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(invoiceRepoProvider);
      final number = await repo.nextNumber();
      await repo.add(Invoice(
        id: '',
        number: number,
        customerName: _customer.text.trim(),
        date: _date,
        lines: _parsedLines,
        vatRate: _vatRate,
        paid: _paid,
      ));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('مش قادر أحفظ: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vatAmount = _subtotal * _vatRate;
    return Scaffold(
      appBar: AppBar(title: const Text('فاتورة جديدة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _customer,
            decoration: const InputDecoration(labelText: 'اسم العميل'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _vat,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'نسبة الضريبة %'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text('${_date.day}/${_date.month}/${_date.year}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('البنود', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ..._lines.asMap().entries.map((e) {
            final i = e.key;
            final l = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      TextField(
                        controller: l.desc,
                        decoration: const InputDecoration(labelText: 'الوصف'),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: l.qty,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(labelText: 'الكمية'),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: l.price,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(labelText: 'السعر'),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          IconButton(
                            onPressed: _lines.length == 1
                                ? null
                                : () {
                                    final removed = _lines.removeAt(i);
                                    removed.dispose();
                                    setState(() {});
                                  },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          TextButton.icon(
            onPressed: () => setState(() => _lines.add(_LineController())),
            icon: const Icon(Icons.add),
            label: const Text('بند جديد'),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _row('المجموع', _subtotal),
                  _row('الضريبة', vatAmount),
                  const Divider(),
                  _row('الإجمالي', _subtotal + vatAmount, bold: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            value: _paid,
            onChanged: (v) => setState(() => _paid = v),
            title: const Text('مدفوعة'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'بيحفظ...' : 'حفظ الفاتورة'),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value.toStringAsFixed(2),
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                  fontSize: bold ? 18 : 14)),
        ],
      ),
    );
  }
}

