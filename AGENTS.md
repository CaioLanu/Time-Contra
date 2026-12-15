# Time-Contra

Marketplace de aluguel de campos de futebol: o gestor anuncia o campo e controla a agenda, o locatário busca no
mapa e reserva. Os requisitos estão em [docs/product/requirements/](docs/product/requirements/README.md).

## Stack

- **App:** Flutter, um código só para Android, iOS e web.
- **Backend:** Supabase: Postgres com PostGIS, Auth, Storage e Edge Functions. As regras dessa parte estão em
  [supabase/AGENTS.md](supabase/AGENTS.md).
- **Estado:** `ChangeNotifier`, lido na tela com `ListenableBuilder`.
- **Injeção de dependência:** pelo construtor. O `lib/routing/router.dart` cria cada view model e passa os
  repositories para ele.
- **Rotas:** `go_router`.
- **Pacotes:** pub, pelo Flutter SDK.

## Linguagens e scripts

- O app é escrito em Dart. O backend é SQL (migrations) e TypeScript (Edge Functions).
- Um script novo do repo é escrito em Dart e roda com `dart run`.

## Architecture

O app segue o [guia de arquitetura do Flutter](https://docs.flutter.dev/app-architecture/guide), no layout do
[estudo de caso](https://docs.flutter.dev/app-architecture/case-study) dele. O fluxo de dados é sempre:

```text
view → view model → repository → service → Supabase
```

### Onde cada arquivo novo vai

| Arquivo | Lugar |
| --- | --- |
| Tela de uma feature e seus widgets | `lib/ui/<feature>/widgets/<feature>_screen.dart` |
| View model de uma tela | `lib/ui/<feature>/view_models/` |
| Widget ou tema usado por mais de uma feature | `lib/ui/core/ui/`, `lib/ui/core/themes/` |
| Tipo de dado do app | `lib/domain/models/` |
| Use-case | `lib/domain/use_cases/` |
| Fonte da verdade de um tipo de dado | `lib/data/repositories/` |
| Acesso a uma fonte de dados (Supabase, plataforma) | `lib/data/services/` |
| Formato de dado da API | `lib/data/model/` |
| Rotas | `lib/routing/` |
| Teste | `test/`, espelhando `lib/`; fakes em `test/fakes/` |

As features de `lib/ui/` são as áreas do SRS: `accounts`, `fields`, `search`, `bookings`, `payments`,
`analytics`, `tournaments`.

### Quem importa quem

- Um arquivo em `ui/<feature>/widgets/` importa só o view model da sua tela, `ui/core/` e `domain/models/`.
  Nunca importa `data/`.
- Um view model importa `data/repositories/`, `domain/use_cases/` e `domain/models/`. Nunca importa
  `data/services/` nem `supabase_flutter`. Hoje os view models de `accounts` importam
  `data/services/auth_service.dart` por causa do `AuthFailure`; a correção é a issue #11.
- Cada view tem exatamente um view model.
- Um repository importa `data/services/`, `data/model/` e `domain/models/`. Nunca importa outro repository nem
  `ui/`. Dados de dois repositories se juntam no view model ou num use-case.
- Só `data/services/` importa `supabase_flutter`. Um service não guarda estado e cobre uma fonte de dados.
- `domain/` não importa `ui/` nem `data/`.
- Um use-case só existe quando a lógica junta repositories ou é usada por mais de um view model.
- Uma regra que o banco pode garantir (uma constraint ou uma policy de RLS) fica no Postgres, não no app.

## Branches

`homolog` é a branch de integração: todo PR vai para ela, e é nela que o app é testado. `main` é produção e
recebe só o merge de `homolog` quando uma versão é aprovada.

`homolog` é a branch padrão do repo, então o `closes #n` de um PR fecha a issue no merge em `homolog`, e ela vai
para Done. O status Staging do Project não acontece sozinho: quem quiser usá-lo marca a issue à mão antes do
merge.

## Language

O repo é em PT-BR: docs, textos da interface, comentários no código e este arquivo. Código, nomes de arquivos e
pastas, branches e commits são em inglês.

## Project skills

Ficam em `.agents/skills/`.

- `gates`: os comandos de cada gate, do app e do Supabase, e o build do site de docs.
- `run`: preparar o toolchain e rodar o app no celular, no emulador ou na web.
- `design`: o Figma, e como uma tela vira página em `docs/product/design/`.
