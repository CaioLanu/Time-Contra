---
name: design
description: Use ao desenhar ou documentar uma tela, ou ao mudar a marca ou os tokens.
---

# Design

As telas são desenhadas no Figma. O link do arquivo entra em `docs/product/design/README.md` quando o arquivo
existir.

Cada tela documentada vira `docs/product/design/pages/<feature>/<tela>.md`: a imagem exportada do Figma,
primeiro na largura do celular e depois no desktop, e a especificação da tela. A spec da feature linka a página.

A marca e os tokens ficam em `docs/product/design/brand/` e `docs/product/design/tokens.md`. Quem muda um token
muda também o `docs/assets/stylesheets/docs-theme.css`, que dá as cores do site de docs. Hoje ainda não há marca
nem tokens, e o site usa as cores padrão do Zensical.
