import 'package:chef_core/chef_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://18.231.180.182/api/mobile',
);

void main() {
  runApp(CozinhaApp(api: ChefApi(baseUrl: apiUrl)));
}
