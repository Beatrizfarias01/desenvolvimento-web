# Ritmo

Aplicativo web (Flutter) para gestão integrada da rotina docente: tarefas priorizadas pela matriz urgente/importante, calendário e gráficos de acompanhamento.

## Rodar localmente

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x e Google Chrome.

```bash
cd ritmo
flutter pub get
flutter run -d chrome
```

Na tela de login, clique em **Usar conta de demonstração** (professora@ritmo.app / ritmo123).

## Testes

```bash
flutter test
```

- `test/domain/`: testes unitários da regra de priorização e das métricas semanais.
- `test/presentation/`: testes de interface que simulam o uso real (login, criação, conclusão, filtro e exclusão de tarefas).

## Gerar a versão de produção

```bash
flutter build web --release
```

Os arquivos ficam em `build/web/`.

## Estrutura

```
lib/
  app/           tema e widget raiz
  core/          formatação de datas e validação de formulários
  domain/        entidades, regras de negócio e contratos dos repositórios (Dart puro)
  data/memoria/  repositórios em memória e dados de demonstração
  state/         providers Riverpod (liga domínio, dados e telas)
  presentation/  telas e widgets
```

A fonte de dados é escolhida em `lib/state/providers.dart`. Hoje ela usa repositórios em memória. Para usar o Firebase, basta implementar as interfaces de `lib/domain/repositories/repositorios.dart` em `lib/data/firebase/` e trocar os três providers de repositório.
