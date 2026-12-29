import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_filter.dart';
import 'package:wallet_unsaac/features/dashboard/domain/services/dashboard_calculator.dart';

import '../support/test_data.dart';

void main() {
  test('el último día incluye las 23:59 y excluye el día siguiente', () {
    final data = DashboardCalculator.calculate(
      [
        foodNovember.copyWith(date: DateTime(2026, 11, 30, 23, 59, 59)),
        transportNovember.copyWith(date: DateTime(2026, 12, 1)),
      ],
      filter: DashboardFilter(
        from: DateTime(2026, 11, 30, 12),
        to: DateTime(2026, 11, 30),
      ),
    );

    expect(data.count, 1);
    expect(data.expenses, foodNovember.amount);
    expect(data.monthlyBalance, [
      MonthlyBalance(year: 2026, month: 11, balance: -foodNovember.amount),
    ]);
  });

  test('ordena meses entre años y conserva un mes con saldo cero', () {
    final data = DashboardCalculator.calculate([
      incomeNovember.copyWith(date: DateTime(2027, 1, 1), amount: 100),
      foodNovember.copyWith(date: DateTime(2027, 1, 31), amount: 100),
      transportNovember.copyWith(date: DateTime(2026, 12, 31), amount: 25),
    ]);

    expect(data.monthlyBalance, const [
      MonthlyBalance(year: 2026, month: 12, balance: -25),
      MonthlyBalance(year: 2027, month: 1, balance: 0),
    ]);
    expect(data.count, 3);
    expect(data.balance, -25);
    expect(data.expensesByCategory.map((item) => item.category), [
      foodNovember.category,
      transportNovember.category,
    ]);
    expect(data.income, 100);
    expect(data.expenses, 125);
  });
}
