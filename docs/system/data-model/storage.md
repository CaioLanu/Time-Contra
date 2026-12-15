# Armazenamento

- **Motor:** Postgres gerenciado pelo Supabase, com as extensões PostGIS (localização e distância) e
  `moddatetime` (mantém `updated_at`).
- **Migrations:** em `supabase/migrations/`, criadas com `supabase migration new`. A primeira cria `profiles`,
  o trigger de cadastro e o bucket `avatars`.
- **Seed:** `supabase/seed.sql`, só para o ambiente local, com uma conta de gestor e uma de locatário confirmadas.
- **Tabela `profiles`:** RLS ligado. O usuário autenticado lê, cria e altera só a própria linha, e só pode alterar
  `name`, `phone` e `avatar_path`. Não há policy de exclusão. `anon` não tem acesso.
- **Trigger `on_auth_user_created`:** quando um usuário nasce no Supabase Auth com `role` nos metadados (cadastro
  por e-mail), grava a linha de `profiles`. Sem `role` (Google ou Apple), não grava nada.
- **Arquivos:** bucket privado `avatars` no Storage, `avatars/<id do usuário>/`, JPEG ou PNG de até 5 MB. Só o
  dono lê, grava, troca e apaga.
- **Índices:** a chave primária de `profiles` cobre todo acesso atual, que é sempre pelo id do usuário. Os demais
  entram com as tabelas que os [padrões de acesso](access-patterns.md) pedem.
- **Testes:** `supabase/tests/profiles_test.sql`, com pgTAP, roda com `supabase test db`.
