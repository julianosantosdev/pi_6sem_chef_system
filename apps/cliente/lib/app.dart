import 'package:chef_ui/chef_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'ambiente.dart';
import 'mesa/escolher_mesa_tela.dart';

class ClienteApp extends StatelessWidget {
  const ClienteApp({super.key, required this.ambiente});

  final Ambiente ambiente;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cheff System',
      debugShowCheckedModeBanner: false,
      theme: ChefTema.claro(),
      themeMode: ThemeMode.light,
      home: EscolherMesaTela(ambiente: ambiente),
    );
  }
}
