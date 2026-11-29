# ChefSystem: apps mobile

Apps Flutter (Android) que consomem a API ChefSystem, que fica em outro repositório.

```
apps/
  cozinha/        App da cozinha: recebe pedidos e atualiza o status
  cliente/        App das mesas: cardápio, pedido e acompanhamento
packages/
  chef_core/      Models e cliente HTTP compartilhados pelos dois apps
  chef_ui/        Tema visual do Cheff System (cores, fonte Poppins, componentes)
```

Os apps usam só HTTP. O RabbitMQ funciona dentro da API, que publica o pedido criado e o entrega à cozinha.
Como a API não envia eventos para os apps, cada app consulta a API periodicamente para acompanhar o status.

## Rodando

Veja o README de cada app. Resumo:

```bash
cd apps/cliente      # ou apps/cozinha
flutter run                                              # emulador
flutter run --dart-define=API_URL=http://IP_DO_PC:8080   # celular físico
```

## Testes

```bash
(cd packages/chef_core && dart test)
(cd packages/chef_ui && flutter test)
(cd apps/cozinha && flutter test)
(cd apps/cliente && flutter test)
```
