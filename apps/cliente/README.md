# Cliente (mesas)

App Android que fica na mesa. O cliente escolhe a mesa, monta o pedido pelo cardápio, envia para a cozinha e acompanha o preparo.

## Telas

1. **Configurar aparelho**: escolhe a mesa (`GET /mesas`). Só aparece na primeira vez ou depois de "Trocar mesa".
2. **Cardápio**: produtos de `GET /produtos` agrupados por categoria, com botões − / +. O app não deixa pedir mais do que o estoque.
   Categorias que o app não conhece (por exemplo, `SELF_SERVICE`) aparecem no fim, com o nome que vem da API.
3. **Revisão do pedido** (painel que sobe da parte de baixo): mostra os itens e o total e envia com `POST /pedidos`. Se a API recusar (por exemplo, estoque insuficiente), a mensagem aparece ali mesmo e o cardápio é recarregado.
4. **Meus pedidos**: `GET /pedidos?mesaId=` recarregado **a cada 5 s**, com uma linha do tempo:
   **Enviado → Recebido → Em preparo → Pronto**. Quando a cozinha muda o status, aparece um aviso.
   A atualização automática pausa enquanto o app está fora da tela. Também dá para puxar a lista para baixo para atualizar na hora.

"Enviado" e "Recebido" são o mesmo status `ABERTO` na API. O app distingue os dois por `recebidoCozinhaEm`, que a API preenche quando o pedido chega à cozinha pelo RabbitMQ.

## Aparelho fixo na mesa

Cada aparelho fica numa mesa. Na primeira vez, o atendente escolhe a mesa (tela **Configurar aparelho**). A partir daí, o app abre direto nela, mesmo depois de reiniciar.

**Modo atendente:** segure o logo no topo da tela e digite o PIN. Ele tem duas opções:
- **Encerrar atendimento:** quando os clientes vão embora. "Meus pedidos" passa a mostrar só os pedidos feitos depois disso. Os pedidos antigos continuam na API, para o backoffice. Se ainda houver pedido em andamento, o app avisa antes.
- **Trocar mesa:** volta para a tela de configuração.

Por dentro, o app guarda no aparelho (`shared_preferences`) a mesa e o número do último pedido de cada atendimento encerrado. Usamos o número do pedido, e não o horário, para não depender de o relógio do aparelho bater com o do servidor.

O controle é por aparelho. Se dois aparelhos atenderem a mesma mesa, ou se os dados do app forem apagados, cada um terá sua própria visão. Para um controle central (caixa fechando a conta, mesa ocupada ou livre), seria preciso um conceito de "atendimento" na API.

## Rodar

```bash
flutter run                                              # API publicada (padrão, em lib/main.dart)
flutter run --dart-define=API_URL=http://10.0.2.2:8080   # API local (Docker) no emulador
flutter run --dart-define=API_URL=http://IP_DO_PC:8080   # API local num celular físico
flutter run --dart-define=PIN_ATENDENTE=4321              # PIN do modo atendente (padrão: 1234)
```

A URL entra na compilação: depois de trocá-la, pare o app e rode `flutter run` de novo (hot reload não basta).
Ao trocar de API, apague os dados do app (ou use "Trocar mesa"): a mesa e o corte salvos pertencem à API anterior.

## Código

| Arquivo | Papel |
|---|---|
| `lib/main.dart` | URL da API e PIN; carrega a mesa salva e abre o app |
| `lib/ambiente.dart` | Dependências compartilhadas (API, mesa salva, PIN, intervalo de 5 s) |
| `lib/app.dart` | `MaterialApp` com o tema; a primeira tela é a escolha da mesa |
| `lib/carregando_ou_erro.dart` | Indicador de carregamento ou erro com "Tentar de novo" |
| `lib/mesa/config_mesa.dart` | O que fica salvo no aparelho: mesa e corte do atendimento |
| `lib/mesa/escolher_mesa_tela.dart` | Escolha da mesa; se já houver mesa salva, vai direto para ela |
| `lib/mesa/modo_atendente.dart` | PIN e opções do atendente |
| `lib/mesa/mesa_home.dart` | Abas Cardápio / Meus pedidos; é dono dos controllers |
| `lib/cardapio/carrinho.dart` | Itens escolhidos (produto → quantidade) |
| `lib/cardapio/cardapio_controller.dart` | Carrega os produtos e agrupa por categoria |
| `lib/cardapio/cardapio_tela.dart` | Lista do cardápio e o botão "Ver pedido" |
| `lib/cardapio/resumo_pedido_sheet.dart` | Revisão e envio do pedido |
| `lib/pedidos/pedidos_mesa_controller.dart` | Atualização periódica e detecção de mudança de status |
| `lib/pedidos/etapa_pedido.dart` | Como o status aparece para o cliente |
| `lib/pedidos/pedidos_mesa_tela.dart` | Cards com a linha do tempo |

O visual (cores, fonte, botões) vem do tema compartilhado em [`packages/chef_ui`](../../packages/chef_ui).

## Testes

```bash
flutter test
```
