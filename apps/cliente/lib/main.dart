import 'package:chef_core/chef_core.dart';
import 'package:material_ui/material_ui.dart';

import 'ambiente.dart';
import 'app.dart';
import 'mesa/config_mesa.dart';

/// Endereço da API. Troque ao rodar:
///   flutter run --dart-define=API_URL=http://192.168.0.10:8080
/// O padrão 10.0.2.2 é o "localhost" do PC visto de dentro do emulador Android.
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8080');

/// PIN do modo atendente (segurar o logo da barra superior). Troque no build:
///   flutter run --dart-define=PIN_ATENDENTE=4321
const pinAtendente = String.fromEnvironment('PIN_ATENDENTE', defaultValue: '1234');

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
