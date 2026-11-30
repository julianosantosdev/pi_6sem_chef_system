# chef_core

Código compartilhado entre os apps **cliente** e **cozinha**:

- `models/`: `Mesa`, `Produto`, `Pedido`, `ItemPedido` e `StatusPedido`, que espelham os DTOs da API, e `NovoItemPedido`, o item enviado no `POST /pedidos`.
  Os preços ficam em centavos (`int`), para não acumular erro de ponto flutuante; `formatarCentavos` mostra como "R$ 12,50".
- `api/`: `ChefApi`, o cliente HTTP com todos os endpoints, e `ApiException`, o erro no formato `StandardError`.
- `ConsultaPeriodica`: o polling usado pelos dois apps. Faz uma consulta por vez, pausa e retoma, e descarta respostas que ficaram velhas.

Quando um DTO mudar na API, ajuste o model aqui e rode `dart test`.
