import 'package:flutter_test/flutter_test.dart';
import 'package:prism/models/fund.dart';
import 'package:prism/models/holding.dart';
import 'package:prism/models/nav_point.dart';
import 'package:prism/models/scheme.dart';
import 'package:prism/models/sip_result.dart';

void main() {
  group('Fund', () {
    test('fromJson parses required and optional fields', () {
      final f = Fund.fromJson({
        'id': 'a',
        'name': 'Test Fund',
        'category': 'MID_CAP',
        'expense_ratio': 1, // int from JSON must become double
        'aum_cr': 1234.5,
      });
      expect(f.id, 'a');
      expect(f.amc, isNull);
      expect(f.expenseRatio, 1.0);
      expect(f.aumCr, 1234.5);
    });

    test('fundType derives from category', () {
      Fund f(String c) => Fund(id: '1', name: 'n', category: c);
      expect(f('LARGE_CAP').fundType, 'Equity');
      expect(f('ELSS').fundType, 'Tax Saving (ELSS)');
      expect(f('INDEX').fundType, 'Index');
      expect(f('DEBT').fundType, 'Debt');
      expect(f('BALANCED_ADVANTAGE').fundType, 'Hybrid');
      expect(f('WEIRD').fundType, 'WEIRD');
    });

    test('fromJson throws when a required field is missing', () {
      expect(() => Fund.fromJson({'id': 'a', 'name': 'x'}), throwsA(isA<TypeError>()));
    });
  });

  test('NavPoint.fromJson parses date and number', () {
    final p = NavPoint.fromJson({'nav_date': '2024-01-31', 'nav_value': 10});
    expect(p.date, DateTime(2024, 1, 31));
    expect(p.navValue, 10.0);
  });

  test('Holding.fromJson', () {
    final h = Holding.fromJson({'company_name': 'HDFC Bank', 'allocation_pct': 7});
    expect(h.companyName, 'HDFC Bank');
    expect(h.allocationPct, 7.0);
    expect(h.id, isNull);
  });

  test('Scheme.fromJson defaults isPrimary to false', () {
    final s = Scheme.fromJson({
      'scheme_id': 's',
      'scheme_code': '123',
      'plan_type': 'DIRECT',
      'option_type': 'GROWTH',
    });
    expect(s.isPrimary, isFalse);
    expect(s.expenseRatio, isNull);
  });

  group('SipResult.calculate', () {
    test('zero return means corpus equals amount invested', () {
      final r = SipResult.calculate(monthlyAmount: 1000, years: 2, annualReturn: 0);
      expect(r.totalInvested, 24000);
      expect(r.expectedValue, closeTo(24000, 1e-9));
      expect(r.gains, closeTo(0, 1e-9));
      expect(r.yearlyGrowth.length, 2);
      expect(r.yearlyGrowth.last.invested, 24000);
    });

    test('12% for 1 year matches the annuity-due formula', () {
      final r = SipResult.calculate(monthlyAmount: 1000, years: 1, annualReturn: 12);
      // FV = P * ((1+i)^n - 1)/i * (1+i), i = 0.01, n = 12
      expect(r.expectedValue, closeTo(12809.33, 0.01));
      expect(r.gains, closeTo(r.expectedValue - 12000, 1e-9));
    });
  });
}
