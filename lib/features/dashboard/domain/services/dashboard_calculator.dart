import 'package:wallet_unsaac/core/utils/date_format.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_filter.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Cálculos del panel financiero.
///
/// Es una clase pura: no conoce Flutter, Firestore ni el bloc. Recibe la lista
/// de movimientos y un filtro, y devuelve un [DashboardData] listo para pintar.
/// Al ser pura se puede probar con casos límite sin levantar widgets.
abstract final class DashboardCalculator {
  /// Calcula los indicadores del panel.
  ///
  /// Reglas que debe cumplir la implementación completa:
  /// - aplicar [DashboardFilter.type] y el rango inclusivo [from]–[to] por día;
  /// - sumar ingresos y egresos del conjunto filtrado;
  /// - `expensesByCategory`: solo egresos, agrupados por categoría, ordenados
  ///   de mayor a menor monto (desempate alfabético);
  /// - `monthlyBalance`: suma de `signedAmount` agrupada por año-mes, ordenada
  ///   ascendentemente;
  /// - si no hay movimientos que cumplan el filtro, devolver
  ///   `DashboardData.empty()`;
  /// - si `from` es posterior a `to`, devolver vacío.
  static DashboardData calculate(
    List<Movement> movements, {
    DashboardFilter filter = const DashboardFilter(),
  }) {
    final from = filter.from == null ? null : dateOnly(filter.from!);
    final to = filter.to == null ? null : dateOnly(filter.to!);
    if (from != null && to != null && from.isAfter(to)) {
      return const DashboardData.empty();
    }

    var income = 0.0;
    var expenses = 0.0;
    var count = 0;
    final categories = <String, double>{};
    final months = <DateTime, double>{};
    for (final movement in movements) {
      if (filter.type != null && movement.type != filter.type) continue;
      final day = dateOnly(movement.date);
      if (from != null && day.isBefore(from)) continue;
      if (to != null && day.isAfter(to)) continue;

      count += 1;
      if (movement.isIncome) {
        income += movement.amount;
      } else {
        expenses += movement.amount;
        categories.update(
          movement.category,
          (total) => total + movement.amount,
          ifAbsent: () => movement.amount,
        );
      }
      final month = DateTime(movement.date.year, movement.date.month);
      months.update(
        month,
        (total) => total + movement.signedAmount,
        ifAbsent: () => movement.signedAmount,
      );
    }
    if (count == 0) return const DashboardData.empty();

    final expensesByCategory =
        categories.entries
            .map(
              (entry) =>
                  CategoryTotal(category: entry.key, amount: entry.value),
            )
            .toList()
          ..sort((a, b) {
            final byAmount = b.amount.compareTo(a.amount);
            return byAmount != 0 ? byAmount : a.category.compareTo(b.category);
          });
    final orderedMonths = months.keys.toList()..sort();
    return DashboardData(
      income: income,
      expenses: expenses,
      balance: income - expenses,
      count: count,
      expensesByCategory: expensesByCategory,
      monthlyBalance: [
        for (final month in orderedMonths)
          MonthlyBalance(
            year: month.year,
            month: month.month,
            balance: months[month]!,
          ),
      ],
    );
  }
}
