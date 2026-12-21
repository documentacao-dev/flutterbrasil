---
title: Sidenav
description: >-
  Aprenda sobre como adicionar e configurar o sidenav do
  site de documentação Dart e Flutter.
ia-translate: true
sitemap: false
noindex: true
showBreadcrumbs: true
---

:::warning
Este documento é um trabalho em andamento.
:::

O sidenav apresenta a arquitetura geral de informações do site
e fornece aos desenvolvedores acesso à documentação por tópico.

Os conteúdos do sidenav são configurados em
arquivos [YAML][] no diretório `/src/data/sidenav/`.
Cada arquivo nesse diretório define um sidenav nomeado,
com o nome do arquivo (sem extensão) servindo como chave.
As páginas selecionam qual sidenav exibir através do campo `sidenav` do front matter.
Se nenhum sidenav for especificado, o sidenav `default` é usado.

[YAML]: https://yaml.org/

## Add a page

## Remove a page

## Hide pages unless open

## Icons for top-level sections

Para exibir um ícone do Material Symbols ao lado do título de uma seção
de nível superior, defina o campo YAML opcional `icon` com o nome canônico
do ícone. Por exemplo, use `icon: 10k` para a constante Dart
`MaterialSymbols.icon_10k`.

O sidenav renderiza esses ícones como SVGs inline.
Navegue pelo [catálogo do Material Symbols][Material Symbols catalog]
do Google para visualizar os ícones. As chaves entre aspas do mapa
`_byName` na [lista de ícones suportados][supported icon list]
fornecem os nomes canônicos, exceto as chaves que terminam em `_filled`,
que selecionam a variante preenchida de um ícone.

[Material Symbols catalog]: https://fonts.google.com/icons
[supported icon list]: https://raw.githubusercontent.com/flutter/website/main/packages/site_shared/lib/src/icon/material_symbols_data.dart

## Infrastructure
