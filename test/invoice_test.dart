import 'package:fatoura/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Invoice totals', () {
    test('subtotal sums the line totals', () {
      final inv = Invoice(
        id: '1',
        number: 'INV-0001',
        customerName: 'Test',
        date: DateTime(2026, 1, 1),
        lines: [
          InvoiceLine(description: 'A', qty: 2, unitPrice: 100),
          InvoiceLine(description: 'B', qty: 1, unitPrice: 50.25),
        ],
        vatRate: 0.14,
        paid: false,
      );

      expect(inv.subtotal, 250.25);
      expect(inv.vat, 35.04);
      expect(inv.total, 285.29);
    });

    test('rounds floating point drift', () {
      final inv = Invoice(
        id: '1',
        number: 'INV-0002',
        customerName: 'Test',
        date: DateTime(2026, 1, 1),
        lines: [
          InvoiceLine(description: 'A', qty: 1, unitPrice: 0.1),
          InvoiceLine(description: 'B', qty: 1, unitPrice: 0.1),
          InvoiceLine(description: 'C', qty: 1, unitPrice: 0.1),
        ],
        vatRate: 0,
        paid: false,
      );

      expect(inv.subtotal, 0.3);
      expect(inv.total, 0.3);
    });

    test('zero vat leaves the total equal to the subtotal', () {
      final inv = Invoice(
        id: '1',
        number: 'INV-0003',
        customerName: 'Test',
        date: DateTime(2026, 1, 1),
        lines: [InvoiceLine(description: 'A', qty: 3, unitPrice: 10)],
        vatRate: 0,
        paid: true,
      );

      expect(inv.vat, 0);
      expect(inv.total, 30);
    });
  });
}