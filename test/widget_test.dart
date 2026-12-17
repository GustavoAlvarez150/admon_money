import 'package:admon_money_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('parses monetary input with common separators', () {
    expect(parseMoney('1,250.50'), 125050);
    expect(parseMoney('1,250'), 125000);
    expect(parseMoney('1250,50'), 125050);
    expect(parseMoney('12.345'), isNull);
  });

  testWidgets('unlocks and records a fund and debt payment', (tester) async {
    await tester.pumpWidget(MoneyApp(authenticate: () async => true));

    expect(find.text('Desbloquea de forma segura'), findsOneWidget);
    await tester.tap(find.text('Desbloquear'));
    await tester.pumpAndSettle();
    expect(find.text('Deuda total'), findsOneWidget);

    await tester.tap(find.text('Apartados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agregar dinero'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Mercado Pago');
    await tester.enterText(find.byType(TextField).at(1), '1000');
    await tester.enterText(find.byType(TextField).at(2), 'Ahorro');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Mercado Pago'), findsOneWidget);
    expect(find.text('\$1,000.00'), findsNWidgets(2));

    await tester.tap(find.text('Mercado Pago'));
    await tester.pumpAndSettle();
    expect(find.text('Detalle de movimientos'), findsOneWidget);
    expect(find.text('Ahorro'), findsOneWidget);
    expect(find.text('+\$1,000.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Agregar dinero'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Mercado Pago');
    await tester.enterText(find.byType(TextField).at(1), '200');
    await tester.enterText(find.byType(TextField).at(2), 'Abono extra');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('\$1,200.00'), findsNWidgets(2));
    await tester.tap(find.text('Mercado Pago'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Eliminar concepto'), findsNothing);
    await tester.tap(find.byTooltip('Cerrar detalle'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Deudas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nueva deuda'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Tarjeta BBVA');
    await tester.enterText(find.byType(TextField).at(1), '700');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Tarjeta BBVA'), findsOneWidget);
    expect(find.text('\$700.00'), findsNWidgets(2));
    await tester.tap(find.text('Tarjeta BBVA'));
    await tester.pumpAndSettle();
    expect(find.text('Saldo inicial'), findsOneWidget);
    await tester.tap(find.byTooltip('Cerrar detalle'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Aumentar o pagar deuda'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '250');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('\$450.00'), findsNWidgets(2));
    await tester.tap(find.text('Tarjeta BBVA'));
    await tester.pumpAndSettle();
    expect(find.text('Pago desde Mercado Pago'), findsOneWidget);
    expect(find.text('-\$250.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Cerrar detalle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apartados'));
    await tester.pumpAndSettle();
    expect(find.text('\$950.00'), findsNWidgets(2));

    await tester.tap(find.text('Deudas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tarjeta BBVA'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Eliminar concepto'), findsNothing);
    await tester.tap(find.byTooltip('Cerrar detalle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apartados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mercado Pago'));
    await tester.pumpAndSettle();
    expect(find.text('Pago a Tarjeta BBVA'), findsOneWidget);
    expect(find.byTooltip('Eliminar concepto'), findsNothing);
    await tester.tap(find.byTooltip('Eliminar apartado').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Mercado Pago'), findsNothing);
    expect(find.text('Crea tu primer apartado'), findsOneWidget);

    await tester.tap(find.text('Deudas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar deuda').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Tarjeta BBVA'), findsNothing);
    expect(find.text('Aún no tienes deudas'), findsOneWidget);
  });

  testWidgets('records an investment with the share count and date', (
    tester,
  ) async {
    await tester.pumpWidget(MoneyApp(authenticate: () async => true));
    await tester.tap(find.text('Desbloquear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inversiones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrar movimiento'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Apple');
    await tester.enterText(find.byType(TextField).at(1), '5000');
    await tester.enterText(find.byType(TextField).at(2), '250');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('\$5,000.00'), findsOneWidget);
    expect(find.textContaining('20.0000 acciones'), findsOneWidget);
    await tester.tap(find.text('Apple'));
    await tester.pumpAndSettle();
    expect(find.text('20.0000 acciones disponibles'), findsOneWidget);
    expect(find.textContaining('Compra · '), findsOneWidget);

    await tester.tap(find.byTooltip('Comprar más'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '2500');
    await tester.enterText(find.byType(TextField).at(2), '250');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('30.0000 acciones'), findsOneWidget);

    await tester.tap(find.text('Apple'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Vender acciones'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '8000');
    await tester.enterText(find.byType(TextField).at(2), '250');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Solo tienes 30.0000.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), '1250');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('25.0000 acciones'), findsOneWidget);
    await tester.tap(find.text('Apple'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Venta · '), findsOneWidget);
    expect(find.byTooltip('Eliminar concepto'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(MoneyApp(authenticate: () async => true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desbloquear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inversiones'));
    await tester.pumpAndSettle();
    expect(find.textContaining('25.0000 acciones'), findsOneWidget);
    await tester.tap(find.text('Apple'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Venta · '), findsOneWidget);
    expect(find.textContaining('Compra · '), findsNWidgets(2));
    await tester.tap(find.byTooltip('Eliminar inversión').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsNothing);
    expect(find.text('Sin inversiones todavía'), findsOneWidget);
  });

  testWidgets('records individual loans per client with interest, moratorio and payments', (
    tester,
  ) async {
    await tester.pumpWidget(MoneyApp(authenticate: () async => true));
    await tester.tap(find.text('Desbloquear'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Préstamos'));
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes préstamos'), findsOneWidget);

    await tester.tap(find.text('Nuevo préstamo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Juan Pérez');
    await tester.enterText(find.byType(TextField).at(1), '1000');
    await tester.enterText(find.byType(TextField).at(2), '10');
    await tester.enterText(find.byType(TextField).at(3), '5');
    await tester.enterText(find.byType(TextField).at(4), '2');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Juan Pérez'), findsOneWidget);
    expect(find.textContaining('Total: \$1,100.00'), findsOneWidget);

    // Segundo préstamo al mismo cliente, calculado de forma individual (2 pagos mensuales = 2 meses al 10% mensual)
    await tester.tap(find.text('Nuevo préstamo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Juan Pérez');
    await tester.enterText(find.byType(TextField).at(1), '500');
    await tester.enterText(find.byType(TextField).at(2), '10');
    await tester.enterText(find.byType(TextField).at(4), '2');
    await tester.tap(find.text('Quincenal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mensual').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Juan Pérez'), findsNWidgets(2));
    expect(find.textContaining('Total: \$600.00'), findsOneWidget);

    await tester.tap(find.textContaining('Total: \$1,100.00'));
    await tester.pumpAndSettle();
    expect(find.text('Interés moratorio'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Otros préstamos de este cliente'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Otros préstamos de este cliente'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Capturar moratorio'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );

    await tester.tap(find.text('Capturar moratorio'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '50');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Total: \$1,150.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Registrar pago'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '550');
    await tester.enterText(find.byType(TextField).at(1), 'Primer abono');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Total: \$1,150.00 · Resta: \$600.00'), findsOneWidget);
  });
}
