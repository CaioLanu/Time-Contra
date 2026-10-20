insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change, email_change_token_new
) values
  ('00000000-0000-0000-0000-000000000000', 'a0000000-0000-0000-0000-000000000001', 'authenticated',
   'authenticated', 'gestor@timecontra.test', extensions.crypt('timecontra-teste', extensions.gen_salt('bf')),
   now(), '{"provider": "email", "providers": ["email"]}',
   '{"name": "Gestor de Teste", "phone": "11912345678", "role": "manager"}', now(), now(), '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000', 'a0000000-0000-0000-0000-000000000002', 'authenticated',
   'authenticated', 'locatario@timecontra.test', extensions.crypt('timecontra-teste', extensions.gen_salt('bf')),
   now(), '{"provider": "email", "providers": ["email"]}',
   '{"name": "Locatário de Teste", "phone": "21987654321", "role": "renter"}', now(), now(), '', '', '', '');

insert into auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
select id, id, jsonb_build_object('sub', id::text, 'email', email), 'email', now(), now(), now()
from auth.users
where email in ('gestor@timecontra.test', 'locatario@timecontra.test');
