---
name: gates
description: Use antes de dar uma mudança por pronta, para rodar os gates do app, do Supabase e do site de docs.
---

# Gates

Rode na raiz do repo, nesta ordem, do mais barato para o mais caro. Cada um precisa sair com 0, sem erro nem
aviso. O toolchain vem do `mise.toml` (veja a skill `run`). O CI, em `.github/workflows/gates.yml`, roda
os mesmos gates em todo PR para `homolog` e `main`; quem muda um gate aqui muda também o workflow.

## App (Flutter)

| Gate | Comando |
| --- | --- |
| Análise estática | `flutter analyze` |
| Checagem de tipos | `flutter analyze`: o analyzer do Dart é o type checker |
| Formatação | `dart format --output=none --set-exit-if-changed .` |
| Build | `flutter build web` e depois `flutter build apk --debug` |
| Testes | `flutter test` |

## Supabase

Os dois comandos precisam do Supabase local de pé: `supabase start`, com o Docker rodando.

| Gate | Comando |
| --- | --- |
| Análise estática | `supabase db lint --fail-on warning` |
| Checagem de tipos | n/a: não existe Edge Function até o M2 |
| Formatação | n/a: não existe Edge Function até o M2 |
| Testes | `supabase test db` |

Quando a primeira Edge Function entrar, os dois n/a viram `deno check` e `deno fmt --check` em
`supabase/functions/`.

## Site de docs

Quando a mudança toca `docs/` ou `zensical.toml`: `uvx zensical==0.1.6 build --strict`, que falha com qualquer aviso.
