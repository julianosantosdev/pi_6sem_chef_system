import 'package:chef_core/chef_core.dart';
import 'package:material_ui/material_ui.dart';

import 'ambiente.dart';
import 'app.dart';
import 'mesa/config_mesa.dart';

const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://18.231.180.182/api/mobile',
);

const pinAtendente = String.fromEnvironment(
  'PIN_ATENDENTE',
  defaultValue: '1234',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = await ConfigMesa.carregar();
  runApp(
    ClienteApp(
      ambiente: Ambiente(
        api: ChefApi(baseUrl: apiUrl),
        config: config,
        pinAtendente: pinAtendente,
      ),
    ),
  );
}
