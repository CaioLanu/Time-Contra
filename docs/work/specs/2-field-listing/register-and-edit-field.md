# 2.1 — Cadastrar e editar campo (gestor)

> **Status:** published
> **Perfil:** UI
> **Módulo:** `lib/ui/fields/`, `lib/data/`, `supabase/`
> **Épico:** #2
> **Requisitos:** FR-FLD-01, FR-FLD-02, NFR-SEC-01
> **Sprint:** 2

## Critérios de aceite

### Referência visual

N/A: ainda não há telas no Figma. O layout segue as regras desta spec e a largura de 390 px (NFR-INTR-01).

### Especificação das telas

| Tela | Rota | O que mostra |
| --- | --- | --- |
| Meus campos | `/manager` | A tela inicial do gestor, que já existe: o cabeçalho da spec 1.1 e a lista dos campos dele, com nome, tipo, bairro e situação, e o botão "Cadastrar campo" |
| Cadastrar campo | `/manager/fields/new` | O formulário com nome, tipo, endereço e estrutura; depois, o mapa para confirmar o pino |
| Editar campo | `/manager/fields/:id` | O mesmo formulário preenchido, o interruptor "Anúncio ativo" e o botão "Horários e preços", que abre a tela da [spec 2.2](schedule-and-prices.md) |

A lista de Meus campos vem ordenada pelo nome. A situação de cada campo é uma destas, na ordem em que é
conferida:

| Situação | Quando |
| --- | --- |
| "Pausado" | `is_active` está desligado |
| "Falta horário ou preço" | O campo não tem nenhuma faixa de horário ou nenhum preço (spec 2.2) |
| "Ativo" | Nos outros casos |

### Caminho de menu

`Meus campos` → `Cadastrar campo`, e `Meus campos` → um campo da lista → `Editar campo`.

### Perfis e permissões

| Perfil / Ação | Permissão | Observação |
| --- | --- | --- |
| Gestor | `role = manager` | Vê as três telas, só com os próprios campos |
| Gestor: cadastrar e editar | dono do campo (`fields.manager_id`) | O banco recusa a gravação em campo de outro gestor |
| Locatário | `role = renter` | Não vê estas telas; lê pela API só os campos com `is_active` ligado, para a busca do épico #3 |
| Sem sessão | nenhuma | Sem acesso à tabela `fields` |

---

## Regras de negócio

### 1. Acesso às telas

- As rotas `/manager/fields/...` seguem a regra 1 da [spec 1.1](../1-accounts-access/sign-up-and-sign-in.md):
  só o gestor as abre.
- **Conferência:** ao abrir Editar campo, o app pede o campo pelo id. Se o banco não devolve a linha, porque o
  id não existe ou porque o campo é de outro gestor, o app abre Meus campos e mostra:
  > "Campo não encontrado."

  O app não distingue os dois casos, para não revelar quais campos existem.

#### Origem do fluxo

O botão "Cadastrar campo" ou um campo da lista de Meus campos.

### 2. Isolamento entre gestores (NFR-SEC-01)

- O RLS de `fields` deixa o gestor ler, criar e alterar só as linhas com `manager_id` igual ao id dele.
- O locatário só lê as linhas com `is_active` ligado e não grava nada.
- Sem sessão, não há acesso.
- Ninguém apaga um campo: não há policy de exclusão.

### 3. Dados do campo (FR-FLD-01)

- O gestor informa nome, tipo, endereço e estrutura, com as validações do dicionário de dados.
- O tipo é um só por campo, do catálogo: `society` (Society), `futsal` (Futsal), `field` (Campo) e `sand`
  (Areia).
- A estrutura é uma lista de 0 a 8 itens do catálogo: `locker_room` (Vestiário), `shower` (Chuveiro), `parking`
  (Estacionamento), `bar` (Bar ou lanchonete), `stands` (Arquibancada), `lighting` (Iluminação noturna),
  `covered` (Coberto) e `barbecue` (Churrasqueira).
- O banco recusa um tipo ou um item de estrutura fora do catálogo.

### 4. Endereço pelo CEP

- Quando o CEP tem 8 dígitos, o app consulta o [ViaCEP](https://viacep.com.br) e preenche rua, bairro, cidade e
  UF, que ficam bloqueados.
- Se o ViaCEP responde que o CEP não existe, o app mostra no campo CEP:
  > "CEP não encontrado. Confira o número."
- Se o CEP existe mas não traz rua (o CEP geral de uma cidade pequena), rua e bairro ficam editáveis.
- Se o ViaCEP não responde, rua, bairro, cidade e UF ficam editáveis e o app mostra:
  > "Não foi possível buscar o CEP. Preencha o endereço."

### 5. Localização no mapa

- Ao tocar em "Confirmar no mapa", o app manda o endereço à Geocoding API do Google e abre o mapa
  (`google_maps_flutter`) com o pino no ponto devolvido.
- Se a Geocoding API não acha o endereço, o mapa abre no centro da cidade e o app mostra:
  > "Não encontramos o endereço no mapa. Arraste o pino até o campo."
- O gestor arrasta o pino até a entrada do campo e toca em "Salvar". O ponto vai para `fields.location`.
- Na edição, mudar o CEP ou o número pede uma nova confirmação no mapa antes de salvar.

### 6. Editar campo (FR-FLD-02)

- O gestor altera qualquer dado da regra 3 e o endereço, e toca em "Salvar".
- O que o locatário lê do campo passa a ser o dado novo.

### 7. Pausar o anúncio

- O campo nasce com `is_active` ligado.
- Em Editar campo, o interruptor "Anúncio ativo" liga e desliga `is_active`, gravado ao tocar.
- Desligado, o campo some do que o locatário lê e continua em Meus campos com a situação "Pausado".
- O campo entra na busca do épico #3 quando está ativo e tem faixa de horário e preço (spec 2.2). Isso detalha
  o FR-FLD-01.1: o anúncio fica disponível assim que pode ser alugado.

### 8. Persistência e auditoria

- **Limite do usuário (visível):** "Salvar" e o interruptor "Anúncio ativo".
- **Ação do sistema (interna):** `fields` guarda `created_at` e `updated_at` em UTC, e o `updated_at` é mantido
  pela extensão `moddatetime`. Não há log de alteração: o SRS não pede histórico do anúncio.

---

## Cenários de aceite (Gherkin)

### Cenário 1 — Cadastrar campo (caminho feliz)

```gherkin
Dado que um gestor sem campos está em "Meus campos"
E a lista mostra "Você ainda não cadastrou nenhum campo."
Quando ele toca em "Cadastrar campo"
E informa o nome "Arena Centro", o tipo "Society" e o CEP "01310-100"
Então rua, bairro, cidade e UF aparecem preenchidos e bloqueados
Quando ele informa o número "1000", marca "Vestiário" e toca em "Confirmar no mapa"
Então o mapa abre com o pino no endereço
Quando ele toca em "Salvar"
Então o app abre "Meus campos" com "Arena Centro" na situação "Falta horário ou preço"
E existe uma linha em fields com o manager_id do gestor, type "society" e amenities "{locker_room}"
```

### Cenário 2 — Campo inválido

```gherkin
Dado que o gestor está em "Cadastrar campo"
Quando ele deixa o nome vazio, não escolhe o tipo e toca em "Confirmar no mapa"
Então o app mostra "Informe o nome do campo, com pelo menos 2 letras." e "Escolha o tipo do campo."
E o mapa não abre
```

### Cenário 3 — CEP não encontrado

```gherkin
Dado que o gestor está em "Cadastrar campo"
Quando ele informa o CEP "00000-000"
Então o app mostra "CEP não encontrado. Confira o número."
E rua, bairro, cidade e UF continuam vazios
```

### Cenário 4 — ViaCEP fora do ar

```gherkin
Dado que o ViaCEP não responde
Quando o gestor informa um CEP de 8 dígitos
Então o app mostra "Não foi possível buscar o CEP. Preencha o endereço."
E rua, bairro, cidade e UF ficam editáveis
```

### Cenário 5 — Endereço que o mapa não acha

```gherkin
Dado que a Geocoding API não acha o endereço informado
Quando o gestor toca em "Confirmar no mapa"
Então o mapa abre no centro da cidade
E o app mostra "Não encontramos o endereço no mapa. Arraste o pino até o campo."
```

### Cenário 6 — Editar a estrutura

```gherkin
Dado um campo do gestor com a estrutura "Vestiário"
Quando ele abre o campo, marca "Churrasqueira" e toca em "Salvar"
Então a linha do campo em fields tem amenities "{locker_room,barbecue}"
E um locatário que lê o campo recebe a estrutura nova
```

### Cenário 7 — Pausar o anúncio

```gherkin
Dado um campo ativo do gestor
Quando ele desliga "Anúncio ativo"
Então "Meus campos" mostra o campo na situação "Pausado"
E um locatário que lê fields não recebe esse campo
```

### Cenário 8 — Gestor abre o campo de outro gestor

```gherkin
Dado que o gestor B tem o campo C
Quando o gestor A abre a rota "/manager/fields/<id de C>"
Então o app abre "Meus campos"
E mostra "Campo não encontrado."
```

### Cenário 9 — O banco isola os gestores

```gherkin
Dado que o gestor B tem o campo C
Quando o gestor A pede a linha de C em fields
Então o banco devolve zero linhas
Quando o gestor A altera o nome de C
Então o banco altera zero linhas
```

### Cenário 10 — Ninguém apaga um campo

```gherkin
Dado um campo do gestor
Quando o gestor pede a exclusão da linha em fields
Então o banco apaga zero linhas
```

### Cenário 11 — Locatário não grava campos

```gherkin
Dado que um locatário está com a sessão aberta
Quando ele tenta criar uma linha em fields
Então o banco recusa a gravação
```

### Cenário 12 — Catálogo fora do lugar

```gherkin
Dado um gestor com a sessão aberta
Quando ele grava um campo com type "tennis" ou com amenities "{pool}"
Então o banco recusa a gravação
```

### Cenário 13 — Falha de rede ao salvar

```gherkin
Dado que o gestor preencheu "Cadastrar campo" e confirmou o mapa
E o aparelho está sem conexão
Quando ele toca em "Salvar"
Então o app mostra "Não foi possível salvar o campo. Confira sua conexão e tente de novo."
E os dados preenchidos continuam na tela
```

### Cenário 14 — Falha de rede na lista

```gherkin
Dado que o aparelho está sem conexão
Quando o gestor abre "Meus campos"
Então o app mostra "Não foi possível carregar seus campos. Confira sua conexão e tente de novo."
```

### Cenário 15 — Telas em 390 px

```gherkin
Dado qualquer tela desta spec
Quando ela é aberta em 390 px de largura
Então a rolagem horizontal da página é de 0 px
```

### Cenário 16 — Situação na lista

```gherkin
Dado um campo ativo do gestor sem faixa de horário
Quando o gestor define uma faixa e o preço de 2 times em "Horários e preços"
Então "Meus campos" mostra o campo na situação "Ativo"
```

### Cenário 17 — Mudar o endereço pede o mapa de novo

```gherkin
Dado um campo do gestor com localização confirmada
Quando ele abre o campo e muda o número
Então "Salvar" fica desabilitado
Quando ele toca em "Confirmar no mapa" e confirma o pino
Então "Salvar" fica habilitado
```

---

## Dicionário de dados da tela

### Cadastrar campo e Editar campo

| Campo | Tipo | Habilitado | Obrigatório | Regra / Validação |
| --- | --- | --- | --- | --- |
| `Nome do campo` | Texto (60) | Sim | Sim | 2 a 60 caracteres sem espaços nas pontas. Erro: "Informe o nome do campo, com pelo menos 2 letras." |
| `Tipo` | Opção única | Sim | Sim | O catálogo da regra 3, sem opção marcada no cadastro. Erro: "Escolha o tipo do campo." |
| `CEP` | Texto com máscara | Sim | Sim | 8 dígitos, máscara "00000-000", guardado só com dígitos. Busca da regra 4. Erro de formato: "Informe um CEP com 8 dígitos." |
| `Rua` | Texto (120) | Condicional (regra 4) | Sim | Vem do ViaCEP. Erro: "Informe a rua." |
| `Número` | Texto (10) | Sim | Sim | Até 10 caracteres; aceita "s/n". Erro: "Informe o número, ou s/n." |
| `Complemento` | Texto (60) | Sim | Não | Até 60 caracteres |
| `Bairro` | Texto (80) | Condicional (regra 4) | Sim | Vem do ViaCEP. Erro: "Informe o bairro." |
| `Cidade` | Texto (80) | Condicional (regra 4) | Sim | Vem do ViaCEP. Erro: "Informe a cidade." |
| `UF` | Opção única | Condicional (regra 4) | Sim | Uma das 27 siglas, em ordem alfabética. Vem do ViaCEP. Erro: "Escolha a UF." |
| `Estrutura` | Várias opções | Sim | Não | O catálogo da regra 3, na ordem em que está escrito lá, de 0 a 8 marcados |
| `Localização` | Ponto no mapa | Sim | Sim | Regra 5. Guardado como `geography(Point, 4326)` |
| `Anúncio ativo` | Interruptor | Só em Editar campo | Sim | Regra 7. Nasce ligado |

## Ações das telas

| Ação | Efeito | Regra para habilitar | Mensagens |
| --- | --- | --- | --- |
| Cadastrar campo | Abre Cadastrar campo | Sempre | — |
| Confirmar no mapa | Regra 5 | Sempre; valida os campos ao tocar | Regra 5 |
| Salvar | Grava `fields` e abre Meus campos | Depois de confirmar o mapa; na edição, desabilitado de novo quando o CEP ou o número muda (regra 5) | Erro: "Não foi possível salvar o campo. Confira sua conexão e tente de novo." |
| Anúncio ativo | Regra 7 | Sempre | Erro: "Não foi possível salvar o campo. Confira sua conexão e tente de novo.", e o interruptor volta à posição anterior |
| Horários e preços | Abre a tela da spec 2.2 | Sempre | — |

Lista vazia em Meus campos: "Você ainda não cadastrou nenhum campo." Falha ao carregar: "Não foi possível
carregar seus campos. Confira sua conexão e tente de novo."

---

## Impacto na arquitetura

- **App:** a feature `fields` em `lib/ui/fields/`, as rotas `/manager/fields/new` e `/manager/fields/:id` em
  `lib/routing/`, um repository de campos e services para a tabela `fields`, o ViaCEP e a Geocoding API do
  Google. O mapa é o pacote `google_maps_flutter`.
- **Sistemas externos:** entram no contexto o ViaCEP (CEP → endereço) e a Google Maps Platform (Maps SDK de
  Android e de iOS, Maps JavaScript API e Geocoding API).
- **Implantação:** a chave da Google Maps Platform, restrita ao pacote `br.com.timecontra.app` no Android e no
  iOS e ao domínio da web, entra pelo ambiente e nunca é commitada.
- **Segurança:** o RLS de `fields` da regra 2.

## Impacto no modelo de dados

- **Campo** vira a tabela `fields`: `id` (uuid), `manager_id` (o id do gestor em `profiles`), `name`, `type`
  (`society`, `futsal`, `field` ou `sand`), `amenities` (`text[]` com os itens do catálogo, com índice GIN),
  `postal_code` (8 dígitos), `street`, `number`, `complement` (opcional), `district`, `city`, `state` (sigla da
  UF), `location` (`geography(Point, 4326)`), `slot_minutes` (spec 2.2), `is_active` e `created_at` e
  `updated_at` em UTC.
- A extensão PostGIS passa a ser habilitada, na migration de `fields`.
- RLS em `fields` da regra 2: o gestor lê, cria e altera só os próprios campos; o locatário lê os ativos; não há
  exclusão.

## Fora do escopo

- Fotos do campo: o SRS não pede. Se entrarem, passam por um requisito novo no SRS.
- Excluir um campo: pausar o anúncio cobre o caso sem quebrar as reservas do épico #5.
- Datas bloqueadas e horário nobre: ficam de fora da [spec 2.2](schedule-and-prices.md).
- Fusos diferentes de `America/Sao_Paulo`: esperam a cidade de lançamento (Q5).
- Criar o projeto no Google Cloud com faturamento e a chave da Google Maps Platform: é uma conta do dono do
  produto, e precisa existir antes da tarefa 3.
- Mostrar o anúncio ao locatário e buscar campos: épico #3.

## Divisão em tarefas

| # | Título | Escopo | Critério de aceite | Depende de | Issue |
| --- | --- | --- | --- | --- | --- |
| 1 | Criar a tabela de campos no Supabase | Migration de `fields` com PostGIS, catálogos por `check`, índice GIN e RLS; testes pgTAP em `supabase/tests/` | Cenários 9, 10, 11 e 12 | — | #21 |
| 3 | Listar, cadastrar e editar campo | Meus campos, Cadastrar campo e Editar campo em `lib/ui/fields/`; rotas; repository e services de campos, ViaCEP e Geocoding; `google_maps_flutter` e a chave nas três plataformas | Cenários 1 a 8 e 13 a 17 | 1, 2 | #22 |
