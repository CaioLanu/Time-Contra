# Time-Contra

App para alugar campos de futebol: o gestor anuncia o campo e controla a agenda, o locatário encontra no mapa e
reserva. Flutter (Android, iOS e web) com Supabase.

## Como rodar

Precisa de [mise](https://mise.jdx.dev), Docker e o Android SDK (o `flutter doctor` diz o que falta).

```sh
mise install
supabase start
flutter run -d chrome
```

O `mise install` instala as versões fixadas em `mise.toml`: Flutter, Java, Supabase CLI e Deno. O build de iOS
precisa de um Mac.

## Documentação

[docs/](docs/README.md) tem os requisitos, a arquitetura, o modelo de dados e o roadmap. As regras de trabalho do
repo estão em [AGENTS.md](AGENTS.md).
