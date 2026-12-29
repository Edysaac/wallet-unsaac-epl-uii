import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/category_chart.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/widgets/monthly_chart.dart';

void main() {
  testWidgets('la leyenda larga se ajusta en una pantalla de 320 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const category = 'Alimentación y compras universitarias de la semana';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: CategoryChart(
              data: [CategoryTotal(category: category, amount: 125.75)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('$category: S/ 125.75'), findsOneWidget);
    final pie = tester.widget<PieChart>(find.byType(PieChart));
    expect(pie.data.sections.single.title, '100.0%');
    expect(tester.takeException(), isNull);
  });

  testWidgets('muchos meses permiten scroll y los egresos quedan bajo cero', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final data = [
      for (var month = 1; month <= 8; month++)
        MonthlyBalance(
          year: 2027,
          month: month,
          balance: month.isOdd ? -25 : 50,
        ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MonthlyChart(data: data)),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<BarChart>(find.byType(BarChart));
    expect(chart.data.minY, lessThan(-25));
    expect(chart.data.maxY, greaterThan(50));
    expect(chart.data.barGroups.first.barRods.single.fromY, 0);
    expect(chart.data.barGroups.first.barRods.single.toY, -25);
    expect(tester.getSize(find.byType(BarChart)).width, greaterThan(320));
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
