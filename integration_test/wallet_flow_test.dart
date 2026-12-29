import 'package:integration_test/integration_test.dart';

import '../test/base/app_flows_test.dart' as app_flows;

/// Reutiliza los mismos recorridos de UI sobre Android real/emulado.
/// Los repositorios son demo: no se usan Firebase ni red en estas pruebas.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  app_flows.main();
}
