# Mi dinero

Aplicación Flutter para llevar un control personal de deudas, inversiones y
apartados. La información se guarda localmente en el dispositivo.

## Funciones

- Acceso con la autenticación del sistema: huella/biometría y PIN, patrón o
  código de desbloqueo del dispositivo.
- Deudas con saldo inicial, incrementos y pagos desde un apartado seleccionado.
- Detalle de movimientos en deudas y apartados, con concepto, fecha y monto.
  Los conceptos de apartados se pueden eliminar con confirmación y sus saldos
  relacionados se recalculan. Los pagos no pueden superar el saldo de la deuda
  ni el del apartado.
- Inversiones agrupadas por empresa, con historial de operaciones, acciones
  disponibles y opción de comprar más o vender desde el detalle. Las ventas se
  limitan a las acciones registradas como disponibles.
- Apartados por aplicación o cuenta, con depósitos y concepto. Los pagos de
  deuda también se reflejan como salidas en su historial.

## Ejecutar

```shell
flutter pub get
flutter run
```

Configura una huella/biometría y un método de desbloqueo en el dispositivo para
usar la autenticación. Android e iOS muestran el diálogo nativo y permiten
recurrir a la credencial del teléfono.
