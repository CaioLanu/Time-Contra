begin;
select plan(13);

insert into auth.users (id, email, raw_user_meta_data) values
  ('11111111-1111-1111-1111-111111111111', 'gestor@exemplo.test',
   '{"name": "Gestor Teste", "phone": "11912345678", "role": "manager"}'),
  ('22222222-2222-2222-2222-222222222222', 'locatario@exemplo.test',
   '{"name": "Locatário Teste", "phone": "2133334444", "role": "renter"}'),
  ('33333333-3333-3333-3333-333333333333', 'social@exemplo.test',
   '{"full_name": "Pessoa Social"}');

select results_eq(
  $$select role from public.profiles where id = '11111111-1111-1111-1111-111111111111'$$,
  array['manager'],
  'cadastro por e-mail grava o perfil com o role dos metadados'
);

select is_empty(
  $$select 1 from public.profiles where id = '33333333-3333-3333-3333-333333333333'$$,
  'login social sem role não grava perfil'
);

set local role authenticated;
set local request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';

select results_eq(
  $$select name from public.profiles$$,
  array['Gestor Teste'],
  'o dono lê só o próprio perfil'
);

select is_empty(
  $$select 1 from public.profiles where id = '22222222-2222-2222-2222-222222222222'$$,
  'cenário 14: um usuário não lê o perfil de outro'
);

select lives_ok(
  $$update public.profiles set name = 'Gestor Novo' where id = '11111111-1111-1111-1111-111111111111'$$,
  'o dono altera o próprio nome'
);

select results_eq(
  $$select name from public.profiles where id = '11111111-1111-1111-1111-111111111111'$$,
  array['Gestor Novo'],
  'o nome alterado fica gravado'
);

select throws_ok(
  $$update public.profiles set role = 'renter' where id = '11111111-1111-1111-1111-111111111111'$$,
  '42501',
  null,
  'cenário 13: o banco recusa alterar o role'
);

select results_eq(
  $$select role from public.profiles where id = '11111111-1111-1111-1111-111111111111'$$,
  array['manager'],
  'cenário 13: o role continua manager'
);

select throws_ok(
  $$insert into public.profiles (id, role, name, phone)
    values ('33333333-3333-3333-3333-333333333333', 'renter', 'Intruso', '11900000000')$$,
  '42501',
  null,
  'ninguém grava o perfil de outro usuário'
);

select lives_ok(
  $$insert into storage.objects (bucket_id, name)
    values ('avatars', '11111111-1111-1111-1111-111111111111/foto.jpg')$$,
  'o dono grava a foto na própria pasta'
);

select throws_ok(
  $$insert into storage.objects (bucket_id, name)
    values ('avatars', '22222222-2222-2222-2222-222222222222/foto.jpg')$$,
  '42501',
  null,
  'ninguém grava foto na pasta de outro usuário'
);

set local request.jwt.claim.sub = '33333333-3333-3333-3333-333333333333';

select lives_ok(
  $$insert into public.profiles (id, role, name, phone)
    values ('33333333-3333-3333-3333-333333333333', 'renter', 'Pessoa Social', '31988887777')$$,
  'complete seu cadastro grava o próprio perfil'
);

reset role;

select results_eq(
  $$select role from public.profiles where id = '33333333-3333-3333-3333-333333333333'$$,
  array['renter'],
  'o perfil completado fica gravado com o role escolhido'
);

select * from finish();
rollback;
