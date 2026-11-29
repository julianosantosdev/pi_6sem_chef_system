import 'package:chef_core/chef_core.dart';
import 'package:chef_ui/chef_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../ambiente.dart';
import '../carregando_ou_erro.dart';
import 'mesa_home.dart';

/// Configuração do aparelho: escolhe em qual mesa ele fica.
///
/// Se o aparelho já tem uma mesa salva, abre direto nela.
class EscolherMesaTela extends StatefulWidget {
  const EscolherMesaTela({super.key, required this.ambiente});

  final Ambiente ambiente;

  @override
  State<EscolherMesaTela> createState() => _EscolherMesaTelaState();
}

class _EscolherMesaTelaState extends State<EscolherMesaTela> {
  List<Mesa>? _mesas;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() => _erro = null);
    try {
      final mesas = await widget.ambiente.api.listarMesas();
      mesas.sort((a, b) => a.numero.compareTo(b.numero));
      if (!mounted) return;
      final salva = widget.ambiente.config.mesaId;
      final mesa = mesas.where((m) => m.id == salva).firstOrNull;
      if (mesa != null) {
        _abrir(mesa); // aparelho já configurado
      } else {
        setState(() => _mesas = mesas); // primeira vez (ou a mesa salva foi excluída)
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    }
  }

  Future<void> _abrir(Mesa mesa) async {
    await widget.ambiente.config.definirMesa(mesa.id);
    if (!mounted) return;
    // Substitui a tela: sem "voltar" para a escolha. Trocar de mesa é pelo modo atendente.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MesaHome(ambiente: widget.ambiente, mesa: mesa),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mesas = _mesas;
    return Scaffold(
      appBar: AppBar(title: const TituloComLogo('Configurar aparelho'), flexibleSpace: const GradienteVinho()),
      body: mesas == null
          ? CarregandoOuErro(erro: _erro, onTentar: _carregar)
          : RefreshIndicator(
              onRefresh: _carregar,
              child: CustomScrollView(
                slivers: [
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        'Escolha a mesa em que este aparelho vai ficar. '
                        'Depois, para trocar, segure o logo no topo da tela (modo atendente).',
                        style: TextStyle(color: ChefCores.textoSecundario),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 160,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                      ),
                      itemCount: mesas.length,
                      itemBuilder: (context, i) => _MesaBotao(mesa: mesas[i], onTap: () => _abrir(mesas[i])),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _MesaBotao extends StatelessWidget {
  const _MesaBotao({required this.mesa, required this.onTap});

  final Mesa mesa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Mesa', style: textos.labelLarge?.copyWith(color: ChefCores.textoSecundario)),
            Text(
              '${mesa.numero}',
              style: textos.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: ChefCores.vinho),
            ),
            Text('${mesa.quantidade} lugares', style: textos.bodySmall?.copyWith(color: ChefCores.textoSecundario)),
          ],
        ),
      ),
    );
  }
}
