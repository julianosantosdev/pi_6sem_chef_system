# chef_ui

Tema visual do Cheff System, usado pelos apps **cliente** e **cozinha**. Segue a identidade do sistema web.

- `ChefTema.claro()`: o `ThemeData` dos apps. Usa a fonte Poppins (embutida em `fonts/`, licença OFL), a barra superior vinho e o botão principal verde.
- `ChefCores`: a paleta (vinho `#5D1515`, sucesso `#198754`, dinheiro `#27AE60`, aviso, perigo, info, neutros).
- `GradienteVinho`: o degradê do topo do web, para usar no `flexibleSpace` da AppBar.
- `ChipStatus` e `StatusPedido.cor`: as cores de cada status de pedido.
- `ChefBotoes`: estilos extras de botão (perigo, neutro).
- `PausaEmSegundoPlano`: pausa a atualização automática enquanto o app está fora da tela.

Para trocar uma cor nos dois apps, altere `lib/src/chef_cores.dart`.

## Logo e ícones

- `ChefLogo.branco()` / `ChefLogo.vermelho()`: o chapéu do logo. Use o branco sobre a barra vinho e o vermelho sobre fundo claro.
- `TituloComLogo('Texto')`: título de AppBar com o chapéu à esquerda.
- Os ícones dos apps ficam em `apps/<app>/icone/`: cliente com chapéu vermelho no fundo branco, cozinha com chapéu branco no fundo vinho.

Se o logo mudar, regere as imagens a partir do arquivo original (`tool/logo_original.png`):

```bash
python3 packages/chef_ui/tool/gerar_logo.py <novo_logo.png> .        # na raiz do repo; precisa do Pillow
(cd apps/cliente && dart run flutter_launcher_icons)
(cd apps/cozinha && dart run flutter_launcher_icons)
```
