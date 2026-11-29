import 'package:chef_core/chef_core.dart';
import 'package:chef_ui/chef_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Ações disponíveis só para o atendente.
enum AcaoAtendente { encerrarAtendimento, trocarMesa }

/// Pede o PIN e, se estiver certo, mostra as ações do atendente.
///
/// O aparelho fica na mesa, ao alcance dos clientes: por isso as ações que
/// apagam o histórico da tela ou mudam a mesa ficam atrás do PIN.
Future<AcaoAtendente?> abrirModoAtendente(BuildContext context, {required String pin, required Mesa mesa}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => _DialogoPin(pin: pin),
  );
  if (ok != true || !context.mounted) return null;
  return showModalBottomSheet<AcaoAtendente>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              'Modo atendente · Mesa ${mesa.numero}',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: ChefCores.vinho, fontWeight: FontWeight.w600),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined, color: ChefCores.vinho),
            title: const Text('Encerrar atendimento'),
            subtitle: const Text('Os clientes foram embora: limpa os pedidos da tela para os próximos.'),
            onTap: () => Navigator.pop(context, AcaoAtendente.encerrarAtendimento),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz, color: ChefCores.vinho),
            title: const Text('Trocar mesa'),
            subtitle: const Text('Configura este aparelho para outra mesa.'),
            onTap: () => Navigator.pop(context, AcaoAtendente.trocarMesa),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

class _DialogoPin extends StatefulWidget {
  const _DialogoPin({required this.pin});

  final String pin;

  @override
  State<_DialogoPin> createState() => _DialogoPinState();
}

class _DialogoPinState extends State<_DialogoPin> {
  final _campo = TextEditingController();
  String? _erro;

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  void _confirmar() {
    if (_campo.text == widget.pin) {
      Navigator.pop(context, true);
    } else {
      setState(() => _erro = 'PIN incorreto');
      _campo.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modo atendente'),
      content: TextField(
        controller: _campo,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: 'PIN', errorText: _erro),
        onSubmitted: (_) => _confirmar(),
      ),
      actions: [
        TextButton(
          style: ChefBotoes.neutro,
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Voltar'),
        ),
        FilledButton(onPressed: _confirmar, child: const Text('Entrar')),
      ],
    );
  }
}
