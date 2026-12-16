# Time-Contra

App para alugar campos de futebol: o gestor anuncia o campo e controla a agenda, o locatário encontra no mapa e
reserva. Flutter (Android, iOS e web) com Supabase.

## Como rodar

Precisa de [mise](https://mise.jdx.dev), Docker e o Android SDK (o `flutter doctor` diz o que falta). O
`mise install` instala as versões fixadas em `mise.toml`: Flutter, Java, Supabase CLI e Deno.

```sh
mise install
supabase start
cp .env.example .env
flutter run -d chrome --web-port 8125 --dart-define-from-file=.env
```

Preencha o `.env` com a URL da API e a `PUBLISHABLE_KEY` que o `supabase status` mostra.

- Na web, use sempre a porta 8125: o `supabase/config.toml` só aceita `http://127.0.0.1:8125` como destino do
  link de confirmação de e-mail.
- No emulador Android, rode sem o `-d chrome --web-port 8125` e use `http://10.0.2.2:54321` como URL no `.env`.
- O build de iOS precisa de um Mac.

O seed local cria duas contas de teste, `gestor@timecontra.test` e `locatario@timecontra.test`; a senha está em
`supabase/seed.sql`.

## Comandos

| Para | Comando |
| --- | --- |
| Análise estática e tipos | `flutter analyze` |
| Formatação | `dart format .` |
| Testes do app | `flutter test` |
| Lint do banco | `supabase db lint --fail-on warning` |
| Testes do banco (pgTAP) | `supabase test db` |
| Site de docs local | `uvx zensical==0.1.6 serve --open` |

Os comandos do Supabase precisam do `supabase start` de pé. A lista completa do que roda antes de um PR está em
[.agents/skills/gates](.agents/skills/gates/SKILL.md), e o CI
([.github/workflows/gates.yml](.github/workflows/gates.yml)) roda os mesmos gates em todo PR para `homolog` e
`main`.

## Documentação

[docs/](docs/README.md) tem os requisitos, a arquitetura, o modelo de dados e o roadmap. As regras de trabalho do
repo, incluindo o fluxo de branches (`homolog` → `main`), estão em [AGENTS.md](AGENTS.md).
