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

<<<<<<< pt
Entradas de seção de nível superior suportam um campo opcional `icon` para renderizar um ícone do Material Symbols à esquerda do título da seção. Use o identificador do ícone (por exemplo, `flag`, `download` ou `build`). Esse ícone aparece apenas para os itens de primeiro nível.

Os ícones usam a fonte Material Symbols do site. Escolha identificadores no [catálogo do Material Symbols](https://fonts.google.com/icons) do Google.
||||||| base_en
Top-level section entries support an optional `icon` field to render a Material Symbols icon to the left of the section title. Use the icon's identifier (for example, `flag`, `download`, or `build`). This icon appears only for the first-level items.

Icons use the site's Material Symbols font. Choose identifiers from Google's [Material Symbols catalog](https://fonts.google.com/icons).
=======
To display a Material Symbols icon beside a top-level section title,
set the optional YAML `icon` field to the icon's canonical name.
For example, use `icon: 10k` for the Dart constant `MaterialSymbols.icon_10k`.

The sidenav renders these icons as inline SVGs.
Browse Google's [Material Symbols catalog][] to preview icons.
The quoted keys in the `_byName` map in the site's [supported icon list][]
give the canonical names, except keys ending in `_filled`,
which select an icon's filled variant.

[Material Symbols catalog]: https://fonts.google.com/icons
[supported icon list]: https://raw.githubusercontent.com/flutter/website/main/packages/site_shared/lib/src/icon/material_symbols_data.dart
>>>>>>> new_en

## Infrastructure
