# Time-Contra

App para alugar campos de futebol: o gestor anuncia o campo e controla a agenda, o locatário encontra no mapa e
reserva. Flutter (Android, iOS e web) com Supabase.

## Como rodar

Precisa de [mise](https://mise.jdx.dev), Docker e o Android SDK (o `flutter doctor` diz o que falta).

```sh
mise install
supabase start
cp .env.example .env
flutter run -d chrome --dart-define-from-file=.env
```

Preencha o `.env` com a URL e a chave publicável que o `supabase start` mostra. O seed local cria duas contas de
teste, `gestor@timecontra.test` e `locatario@timecontra.test`; a senha está em `supabase/seed.sql`.

O `mise install` instala as versões fixadas em `mise.toml`: Flutter, Java, Supabase CLI e Deno. O build de iOS
precisa de um Mac.

## Documentação

[docs/](docs/README.md) tem os requisitos, a arquitetura, o modelo de dados e o roadmap. As regras de trabalho do
repo estão em [AGENTS.md](AGENTS.md).
