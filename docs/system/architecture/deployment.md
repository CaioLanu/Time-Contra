# Implantação

## Ambientes

![Implantação em produção](diagrams/deployment.drawio.svg)

| Ambiente | App | Supabase |
| --- | --- | --- |
| Local | `flutter run` no emulador, no aparelho ou no navegador | `supabase start`, em contêineres Docker na máquina |
| Produção | Google Play, App Store e um host do site web, a escolher | Um projeto no Supabase Cloud, com plano a escolher |

O app usa o identificador `br.com.timecontra.app` no Android e no iOS, que também é o esquema do deep link de
confirmação de e-mail. O Supabase Auth aceita redirecionar para esse esquema e para o endereço da web.

A chave da Google Maps Platform fica num projeto do Google Cloud com faturamento, restrita ao pacote
`br.com.timecontra.app` no Android e no iOS e ao domínio da web. Entra no build pelo ambiente e nunca é
commitada. M1.

O host do site web e o plano do Supabase Cloud estão em aberto em [Riscos](risks.md).

## Entrega

Ainda não há CI nem processo de release. Os gates de cada entrega estão em `AGENTS.md` e `supabase/AGENTS.md`,
na seção Commands.
