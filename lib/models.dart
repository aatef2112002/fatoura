import 'package:cloud_firestore/cloud_firestore.dart';

// تقريب لأقرب قرشين عشريين، عشان الجمع بـ double ميعملش فروق صغيرة.
double _round2(double v) => (v * 100).roundToDouble() / 100;

class InvoiceLine {
  final String description;
  final double qty;
  final double unitPrice;

  InvoiceLine({
    required this.description,
    required this.qty,
    required this.unitPrice,
  });

  double get total => _round2(qty * unitPrice);

  Map<String, dynamic> toMap() => {
        'description': description,
        'qty': qty,
        'unitPrice': unitPrice,
      };

  factory InvoiceLine.fromMap(Map<String, dynamic> m) => InvoiceLine(
        description: m['description'] ?? '',
        qty: (m['qty'] ?? 0).toDouble(),
        unitPrice: (m['unitPrice'] ?? 0).toDouble(),
      );
}

class Invoice {
  final String id;
  final String number;
  final String customerName;
  final DateTime date;
  final List<InvoiceLine> lines;
  final double vatRate;
  final bool paid;

  Invoice({
    required this.id,
    required this.number,
    required this.customerName,
    required this.date,
    required this.lines,
    required this.vatRate,
    required this.paid,
  });

  double get subtotal =>
      _round2(lines.fold<double>(0, (s, l) => s + l.total));
  double get vat => _round2(subtotal * vatRate);
  double get total => _round2(subtotal + vat);

  Map<String, dynamic> toMap() => {
        'number': number,
        'customerName': customerName,
        'date': Timestamp.fromDate(date),
        'lines': lines.map((l) => l.toMap()).toList(),
        'vatRate': vatRate,
        'paid': paid,
      };

  factory Invoice.fromMap(String id, Map<String, dynamic> m) => Invoice(
        id: id,
        number: m['number'] ?? '',
        customerName: m['customerName'] ?? '',
        date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
        lines: ((m['lines'] ?? []) as List)
            .map((e) => InvoiceLine.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
        vatRate: (m['vatRate'] ?? 0).toDouble(),
        paid: m['paid'] ?? false,
      );
}