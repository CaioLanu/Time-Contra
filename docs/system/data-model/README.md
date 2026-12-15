# Modelo de dados

O modelo conceitual mostra o produto inteiro; os modelos lógico e físico mostram só o que já existe no banco.

## Modelos lógico e físico

Gerados a partir do catálogo do banco local depois de aplicar 1 migration
(`20261020164952_create_profiles_and_avatars`), em 2026-10-20. Há um módulo só (contas), então os diagramas por
módulo seriam cópias destes e não existem.

![Modelo lógico](diagrams/logical.drawio.svg)

![Modelo físico](diagrams/physical.drawio.svg)

## Entidades

![Modelo conceitual](diagrams/conceptual.drawio.svg)

| Entidade | Significado | Marco |
| --- | --- | --- |
| Usuário | Uma pessoa com conta, nome, telefone, foto opcional e um perfil fixo: gestor ou locatário | M1 |
| Campo | Um campo anunciado por um gestor, com endereço, localização, tipo e estrutura | M1 |
| Disponibilidade | Um intervalo de dia e hora em que o campo pode ser alugado | M1 |
| Preço | O valor do aluguel de um campo para um número de times | M1 |
| Reserva | Um horário de um campo alugado por um locatário, com o número de times e o status de pagamento | M1 |
| Visualização | Uma abertura do anúncio de um campo | M1 |
| Pagamento | O pagamento de uma reserva pelo app, com a comissão retida | M2 |
| Campeonato | Um campeonato num campo, criado por um gestor ou por um locatário | M2 |
| Time | Um time inscrito num campeonato | M2 |
| Inscrição | A vaga que um time ocupa num campeonato | M2 |

## Relações

- Um gestor tem zero ou mais campos; um campo tem exatamente um gestor.
- Um campo tem zero ou mais disponibilidades, preços, reservas e visualizações.
- Um locatário tem zero ou mais reservas; uma reserva tem exatamente um locatário e um campo.
- Uma reserva tem zero ou um pagamento.
- Um campeonato acontece em um campo e tem zero ou mais inscrições; cada inscrição liga um time a um campeonato.

## Invariantes

- Duas reservas de um mesmo campo nunca se sobrepõem no tempo (BR-03).
- Uma reserva tem no mínimo dois times (BR-04).
- A comissão de um pagamento é 5% do valor do aluguel, paga pelo gestor (BR-02).
- Valores em dinheiro são inteiros em centavos de real.
- Horários são instantes com fuso.
- Um gestor só alcança os registros dos próprios campos (NFR-SEC-01).
- O perfil de uma conta não muda depois do cadastro (BR-05): o usuário não tem permissão de alterar a coluna `role`.
- Apagar uma conta do Supabase Auth apaga o perfil dela.
- Nome com 2 a 80 caracteres sem espaços nas pontas; telefone com 10 ou 11 dígitos.

## Mais

- [Padrões de acesso](access-patterns.md)
- [Armazenamento](storage.md)
