import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

/// Gráfica de barras del saldo mensual.
///
/// Debe usar `BarChart` de `fl_chart` con `Key('monthly-chart')`. Si [data]
/// está vacía, mostrar el texto «Sin movimientos para el periodo seleccionado.».
class MonthlyChart extends StatelessWidget {
  const MonthlyChart({super.key, required this.data});

  final List<MonthlyBalance> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Text('Sin movimientos para el periodo seleccionado.');
    }
    final scheme = Theme.of(context).colorScheme;
    final lowest = data.fold<double>(
      0,
      (min, item) => math.min(min, item.balance),
    );
    final highest = data.fold<double>(
      0,
      (max, item) => math.max(max, item.balance),
    );
    final padding = highest == lowest ? 1.0 : (highest - lowest) * 0.15;
    const hiddenTitles = AxisTitles(sideTitles: SideTitles(showTitles: false));

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(constraints.maxWidth, data.length * 64.0),
          height: 240,
          child: BarChart(
            key: const Key('monthly-chart'),
            BarChartData(
              minY: lowest < 0 ? lowest - padding : 0,
              maxY: highest > 0 ? highest + padding : (lowest == 0 ? 1 : 0),
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(show: false),
              extraLinesData: ExtraLinesData(
                horizontalLines: [HorizontalLine(y: 0, color: scheme.outline)],
              ),
              titlesData: FlTitlesData(
                topTitles: hiddenTitles,
                rightTitles: hiddenTitles,
                leftTitles: hiddenTitles,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= data.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          data[index].label,
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                      BarTooltipItem(
                        '${data[groupIndex].label}\n${MoneyFormat.soles(rod.toY)}',
                        TextStyle(color: scheme.onInverseSurface),
                      ),
                ),
              ),
              barGroups: [
                for (var index = 0; index < data.length; index++)
                  BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        fromY: 0,
                        toY: data[index].balance,
                        width: 24,
                        color: data[index].balance < 0
                            ? scheme.error
                            : scheme.primary,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
