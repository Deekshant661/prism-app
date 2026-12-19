import 'package:flutter_test/flutter_test.dart';
import 'package:prism/utils/formatters.dart';

void main() {
  test('null values render as an em dash', () {
    expect(formatReturn(null), '—');
    expect(formatAUM(null), '—');
    expect(formatScore(null), '—');
    expect(formatExpenseRatio(null), '—');
  });

  test('formatReturn signs positives only', () {
    expect(formatReturn(12.34), '+12.3%');
    expect(formatReturn(-4.5), '-4.5%');
    expect(formatReturn(0), '0.0%');
  });

  test('formatINRShort picks K / L / Cr', () {
    expect(formatINRShort(500), '₹500');
    expect(formatINRShort(50000), '₹50.0K');
    expect(formatINRShort(500000), '₹5.0L');
    expect(formatINRShort(10000000), '₹1.0Cr');
  });

  test('formatAUM switches to lakh crore at 10,000 Cr', () {
    expect(formatAUM(5000), '₹5000 Cr');
    expect(formatAUM(25000), '₹2.5L Cr');
  });

  test('formatScore and formatExpenseRatio', () {
    expect(formatScore(78.456), '78.5');
    expect(formatExpenseRatio(0.5), '0.50%');
  });

  test('categoryLabel maps known values and passes unknown through', () {
    expect(categoryLabel('MID_CAP'), 'Mid Cap');
    expect(categoryLabel('BALANCED_ADVANTAGE'), 'Balanced Advantage');
    expect(categoryLabel('OTHER'), 'OTHER');
  });

  test('date formatters', () {
    final d = DateTime(2024, 3, 5);
    expect(formatNavDate(d), "Mar '24");
    expect(formatFullDate(d), '05 Mar 2024');
  });

  test('formatINR groups digits in the Indian style', () {
    expect(formatINR(500000), '₹5,00,000');
    expect(formatINR(10000000), '₹1,00,00,000');
  });
}
