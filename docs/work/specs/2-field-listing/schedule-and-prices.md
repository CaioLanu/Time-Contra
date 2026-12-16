# 2.2 — Definir horários e preços (gestor)

> **Status:** published
> **Perfil:** UI
> **Módulo:** `lib/ui/fields/`, `lib/data/`, `supabase/`
> **Épico:** #2
> **Requisitos:** FR-FLD-03, FR-FLD-04, NFR-SEC-01
> **Sprint:** 2

## Critérios de aceite

### Referência visual

N/A: ainda não há telas no Figma. O layout segue as regras desta spec e a largura de 390 px (NFR-INTR-01).

### Especificação das telas

| Tela | Rota | O que mostra |
| --- | --- | --- |
| Horários e preços | `/manager/fields/:id/schedule` | O nome do campo; a duração do horário; os sete dias da semana, de segunda a domingo, cada um com as suas faixas e o botão "Adicionar faixa"; a tabela de preços por número de times, com o botão "Adicionar preço"; e o botão "Salvar" |

Um **horário** é o bloco que o locatário aluga: começa no início de uma faixa e se repete de `slot_minutes` em
`slot_minutes` minutos até o fim dela. A faixa de segunda 18:00–23:00 com duração de 60 minutos dá os horários
18:00, 19:00, 20:00, 21:00 e 22:00 de toda segunda-feira.

### Caminho de menu

`Meus campos` → um campo → `Editar campo` → `Horários e preços`.

### Perfis e permissões

| Perfil / Ação | Permissão | Observação |
| --- | --- | --- |
| Gestor | `role = manager` e dono do campo (`fields.manager_id`) | Lê e grava as faixas e os preços dos próprios campos |
| Locatário | `role = renter` | Não vê a tela; lê pela API as faixas e os preços dos campos ativos, para a busca do épico #3 |
| Sem sessão | nenhuma | Sem acesso às tabelas |

---

## Regras de negócio

### 1. Acesso à tela

- A rota segue a regra 1 da [spec 2.1](register-and-edit-field.md): só o gestor dono do campo a abre, e um id que
  o banco não devolve leva a Meus campos com:
  > "Campo não encontrado."

#### Origem do fluxo

O botão "Horários e preços" de Editar campo.

### 2. Isolamento entre gestores (NFR-SEC-01)

- O RLS de `field_availability` e de `field_prices` deixa o gestor ler, criar, alterar e apagar só as linhas
  dos próprios campos.
- O locatário só lê as linhas dos campos com `is_active` ligado e não grava nada.
- Sem sessão, não há acesso.

### 3. Duração do horário

- O gestor escolhe 60, 90 ou 120 minutos. O campo nasce com 60.
- A duração fica em `fields.slot_minutes` e vale para todas as faixas do campo.
- Trocar a duração quando alguma faixa deixa de caber em horários inteiros é recusado com:
  > "Ajuste as faixas antes de trocar a duração."

### 4. Faixas por dia da semana (FR-FLD-03)

- Cada dia tem de 0 a 4 faixas. Um dia sem faixa fica fechado.
- Início e fim de uma faixa vão de 00:00 a 24:00, em passos de 30 minutos, com o fim depois do início. Uma faixa
  não atravessa a meia-noite.
- A grade vale toda semana até o gestor mudá-la, no fuso `America/Sao_Paulo`.
- A duração da faixa precisa ser múltiplo da duração do horário. Se não for, o app mostra na faixa:
  > "A faixa precisa caber em horários de {duração} minutos."
- Duas faixas do mesmo dia não se sobrepõem. Se se sobrepõem, o app mostra na segunda:
  > "Esta faixa se sobrepõe a outra do mesmo dia."
- O banco recusa as mesmas três coisas: faixa fora dos passos, faixa que não cabe na duração e sobreposição.

### 5. Preço por número de times (FR-FLD-04)

- O preço vale por horário e é guardado em centavos, de 100 (R$ 1,00) a 1.000.000 (R$ 10.000,00). Fora disso,
  o app mostra:
  > "Informe um preço entre R$ 1,00 e R$ 10.000,00."
- Cada linha tem um número de times de 2 a 20, diferente das outras linhas do campo. Um número repetido mostra:
  > "Já existe um preço para {n} times."
- A linha de 2 times é obrigatória e não pode ser apagada: a tela não mostra "Remover" nela, e o banco recusa a
  exclusão.
- O preço de uma reserva com N times é o da linha com o maior número de times que não passa de N. Com linhas
  para 2 e para 3 times, 2 times pagam o de 2, e 3, 4 ou 5 times pagam o de 3.

### 6. Salvar

- "Salvar" grava a duração, as faixas e os preços juntos: ou tudo é gravado, ou nada muda.
- Se a gravação falha, o app mostra:
  > "Não foi possível salvar os horários e preços. Confira sua conexão e tente de novo."

  e o que o gestor preencheu continua na tela.
- Depois de gravar, o app volta à tela anterior.

### 7. Campo disponível para o locatário (FR-FLD-01.1, FR-FLD-03.1, FR-FLD-04.1)

- Um campo ativo com pelo menos uma faixa e com a linha de 2 times fica disponível para o locatário: ele lê o
  campo, as faixas e os preços. Em Meus campos, a situação passa de "Falta horário ou preço" para "Ativo"
  (cenário 16 da spec 2.1).

### 8. Persistência e auditoria

- **Limite do usuário (visível):** "Salvar".
- **Ação do sistema (interna):** `field_availability` e `field_prices` guardam `created_at` e `updated_at` em
  UTC, com o `updated_at` mantido pela extensão `moddatetime`. Não há log de alteração: o SRS não pede histórico
  da agenda nem dos preços.

---

## Cenários de aceite (Gherkin)

### Cenário 1 — Definir horários e preço (caminho feliz)

```gherkin
Dado que o gestor tem o campo "Arena Centro" na situação "Falta horário ou preço"
Quando ele abre "Horários e preços"
Então a duração mostra 60 minutos
Quando ele adiciona na segunda-feira a faixa 18:00–23:00
E informa R$ 200,00 para 2 times
E toca em "Salvar"
Então o app volta à tela anterior
E um locatário que lê o campo recebe a faixa de segunda 18:00–23:00 e o preço de 20000 centavos para 2 times
```

### Cenário 2 — Preço conforme o número de times (FR-FLD-04.2)

```gherkin
Dado um campo com R$ 200,00 para 2 times e R$ 240,00 para 3 times
Quando o preço é calculado para 2, 3 e 5 times
Então os valores são 20000, 24000 e 24000 centavos
```

### Cenário 3 — Faixa que não cabe na duração

```gherkin
Dado um campo com duração de 90 minutos
Quando o gestor adiciona a faixa 18:00–23:00 e toca em "Salvar"
Então o app mostra "A faixa precisa caber em horários de 90 minutos."
E nada é gravado
```

### Cenário 4 — Faixas sobrepostas

```gherkin
Dado que a segunda-feira tem a faixa 18:00–22:00
Quando o gestor adiciona na segunda-feira a faixa 21:00–23:00
Então o app mostra "Esta faixa se sobrepõe a outra do mesmo dia."
```

### Cenário 5 — Trocar a duração com faixas que não cabem

```gherkin
Dado um campo com duração de 60 minutos e a faixa 18:00–23:00
Quando o gestor escolhe 120 minutos e toca em "Salvar"
Então o app mostra "Ajuste as faixas antes de trocar a duração."
E a duração gravada continua 60 minutos
```

### Cenário 6 — Preço fora dos limites

```gherkin
Dado que o gestor está em "Horários e preços"
Quando ele informa R$ 0,50 para 2 times
Então o app mostra "Informe um preço entre R$ 1,00 e R$ 10.000,00."
```

### Cenário 7 — Número de times repetido

```gherkin
Dado que existe o preço para 3 times
Quando o gestor adiciona outro preço para 3 times
Então o app mostra "Já existe um preço para 3 times."
```

### Cenário 8 — A linha de 2 times fica

```gherkin
Dado um campo com preço para 2 times
Quando o gestor abre "Horários e preços"
Então a linha de 2 times não tem "Remover"
Quando o gestor pede ao banco a exclusão dessa linha
Então o banco apaga zero linhas
```

### Cenário 9 — O banco recusa a grade inválida

```gherkin
Dado um campo com duração de 60 minutos e a faixa de segunda 18:00–22:00
Quando o gestor grava direto no banco a faixa de segunda 18:15–19:15, a faixa 21:00–23:00 ou a faixa 18:00–18:30
Então o banco recusa cada gravação
```

### Cenário 10 — O banco isola os gestores

```gherkin
Dado que o gestor B tem o campo C com faixas e preços
Quando o gestor A pede as faixas e os preços de C
Então o banco devolve zero linhas
Quando o gestor A cria uma faixa em C
Então o banco recusa a gravação
```

### Cenário 11 — Locatário não vê o campo pausado

```gherkin
Dado um campo pausado com faixas e preços
Quando um locatário pede as faixas e os preços desse campo
Então o banco devolve zero linhas
```

### Cenário 12 — Falha de rede ao salvar

```gherkin
Dado que o gestor mudou faixas e preços
E o aparelho está sem conexão
Quando ele toca em "Salvar"
Então o app mostra "Não foi possível salvar os horários e preços. Confira sua conexão e tente de novo."
E o que ele preencheu continua na tela
```

### Cenário 13 — Tela em 390 px

```gherkin
Dado a tela "Horários e preços" com quatro faixas num dia e cinco preços
Quando ela é aberta em 390 px de largura
Então a rolagem horizontal da página é de 0 px
```

### Cenário 14 — Gestor abre os horários do campo de outro gestor

```gherkin
Dado que o gestor B tem o campo C
Quando o gestor A abre a rota "/manager/fields/<id de C>/schedule"
Então o app abre "Meus campos"
E mostra "Campo não encontrado."
```

---

## Dicionário de dados da tela

### Horários e preços

| Campo | Tipo | Habilitado | Obrigatório | Regra / Validação |
| --- | --- | --- | --- | --- |
| `Duração do horário` | Opção única | Sim | Sim | 60, 90 ou 120 minutos; nasce em 60. Regra 3 |
| `Início` (de cada faixa) | Hora | Sim | Sim | 00:00 a 23:30, em passos de 30 minutos. Regra 4 |
| `Fim` (de cada faixa) | Hora | Sim | Sim | 00:30 a 24:00, em passos de 30 minutos, depois do início. Regra 4 |
| `Times` (de cada preço) | Número inteiro | Não na linha de 2 times; sim nas outras | Sim | 2 a 20, sem repetir. Regra 5 |
| `Preço` (de cada preço) | Dinheiro, máscara "R$ 0,00" | Sim | Sim | R$ 1,00 a R$ 10.000,00, guardado em centavos. Regra 5 |

## Ações das telas

| Ação | Efeito | Regra para habilitar | Mensagens |
| --- | --- | --- | --- |
| Adicionar faixa | Acrescenta uma faixa vazia no dia | Até 4 faixas no dia | — |
| Remover (faixa) | Tira a faixa da tela; vale ao salvar | Sempre | — |
| Adicionar preço | Acrescenta uma linha de preço vazia | Até 19 linhas | — |
| Remover (preço) | Tira a linha da tela; vale ao salvar | Em toda linha, menos a de 2 times | — |
| Salvar | Regra 6 | Sempre; valida ao tocar | Erro: "Não foi possível salvar os horários e preços. Confira sua conexão e tente de novo." |

---

## Impacto na arquitetura

- **App:** a tela Horários e preços em `lib/ui/fields/`, a rota `/manager/fields/:id/schedule`, e a agenda e os
  preços no repository de campos.
- **Banco:** uma função que grava a duração, as faixas e os preços numa transação (regra 6), e uma função que
  devolve o preço de um campo para N times (regra 5), que o épico #5 usa na reserva.
- **Segurança:** o RLS de `field_availability` e `field_prices` da regra 2.

## Impacto no modelo de dados

- **Disponibilidade** vira a tabela `field_availability`: `id`, `field_id` (o campo, apagado junto), `weekday`
  (1 a 7, de segunda a domingo, como na ISO 8601), `start_minute` e `end_minute` (minutos desde 00:00, de 0 a
  1440, múltiplos de 30), `created_at` e `updated_at`. Uma constraint de exclusão impede duas faixas
  sobrepostas no mesmo dia do mesmo campo, e um trigger confere o múltiplo de `slot_minutes` e o limite de 4
  faixas por dia.
- **Preço** vira a tabela `field_prices`: `id`, `field_id` (o campo, apagado junto), `teams` (2 a 20, único por
  campo), `price_cents` (100 a 1.000.000), `created_at` e `updated_at`.
- **Campo** ganha `slot_minutes` (60, 90 ou 120; padrão 60), criado já na migration da spec 2.1.
- A extensão `btree_gist` passa a ser habilitada, para a constraint de exclusão.

## Fora do escopo

- Datas bloqueadas (feriado, reforma): pausar o anúncio cobre o caso até lá.
- Preço diferente por dia ou faixa de hora (horário nobre): o SRS não pede.
- Faixa que atravessa a meia-noite.
- Fusos diferentes de `America/Sao_Paulo`: esperam a cidade de lançamento (Q5).
- Reservar dois horários seguidos e calcular os horários livres de uma data: épicos #5 e #3.

## Divisão em tarefas

| # | Título | Escopo | Critério de aceite | Depende de | Issue |
| --- | --- | --- | --- | --- | --- |
| 2 | Definir horários e preços | Migration de `field_availability` e `field_prices` com constraints, triggers, RLS, a função de gravação e a função de preço; testes pgTAP; tela Horários e preços, rota e repository; um campo de cada gestor no `supabase/seed.sql`, para testar a tela pela rota antes da tarefa 3 | Cenários 1 a 14 | 1 | #23 |
