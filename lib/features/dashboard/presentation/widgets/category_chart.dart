import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

/// Gráfica circular de gastos por categoría.
///
/// Debe usar `PieChart` de `fl_chart` con `Key('category-chart')`. Si [data]
/// está vacía, mostrar el texto «Sin gastos para el filtro seleccionado.».
class CategoryChart extends StatelessWidget {
  const CategoryChart({super.key, required this.data});

  final List<CategoryTotal> data;

  @override
  Widget build(BuildContext context) {
    final total = data.fold<double>(0, (sum, item) => sum + item.amount);
    if (data.isEmpty || total <= 0) {
      return const Text('Sin gastos para el filtro seleccionado.');
    }
    Color colorFor(int index) =>
        Colors.primaries[index % Colors.primaries.length];

    return LayoutBuilder(
      builder: (context, constraints) {
        final radius = math.min(80.0, constraints.maxWidth / 2 - 12);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 220,
              child: PieChart(
                key: const Key('category-chart'),
                PieChartData(
                  centerSpaceRadius: 0,
                  sections: [
                    for (var index = 0; index < data.length; index++)
                      PieChartSectionData(
                        value: data[index].amount,
                        color: colorFor(index),
                        radius: radius,
                        title:
                            '${(data[index].amount * 100 / total).toStringAsFixed(1)}%',
                        titleStyle: TextStyle(
                          color:
                              ThemeData.estimateBrightnessForColor(
                                    colorFor(index),
                                  ) ==
                                  Brightness.dark
                              ? Colors.white
                              : Colors.black,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                for (var index = 0; index < data.length; index++)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ColoredBox(
                          color: colorFor(index),
                          child: const SizedBox(width: 10, height: 10),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${data[index].category}: ${MoneyFormat.soles(data[index].amount)}',
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
