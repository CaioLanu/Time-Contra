# Documentação do Time-Contra

O Time-Contra é um marketplace de aluguel de campos de futebol. Esta pasta reúne tudo o que se decide sobre ele
antes e durante a construção.

## Mapa

| Grupo | O que tem |
| --- | --- |
| [Produto](product/README.md) | O que o produto precisa ser: os requisitos e o design |
| [Sistema](system/README.md) | Como o sistema é construído: a arquitetura e o modelo de dados |
| [Trabalho](work/README.md) | O que o trabalho planejou e fez: o roadmap, as sprints e as specs |

As ADRs (`decisions/`) nascem na primeira decisão de arquitetura que um `/tightship:spec` registrar. Ainda não
há guias de uso (`guides/`): o app não tem instalação nem operação para documentar fora do repo.

## Abrir o site local

Com o [uv](https://docs.astral.sh/uv/) instalado, rode na raiz do repo:

```sh
uvx zensical==0.1.6 serve --open
```

O site abre em `http://localhost:8000`, com busca, tema claro ou escuro e exportação para PDF pelo botão do
cabeçalho. No VS Code, a task `docs: serve` roda o mesmo comando.
