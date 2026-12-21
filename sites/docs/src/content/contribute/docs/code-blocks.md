---
title: Blocos de código
description: >-
  Aprenda sobre blocos de código Markdown nos sites de documentação do Dart e Flutter
  e a funcionalidade personalizada e configurabilidade que eles suportam.
sitemap: false
noindex: true
showBreadcrumbs: true
ia-translate: true
---

:::warning
Este documento é um trabalho em progresso.
:::

## Título {:#title}

## Tags

## Números de linha {:#line-numbers}

## Destacar linhas {:#highlight-lines}

## Destacar trechos {:#highlight-spans}

## Diffing

## DartPad

Use um bloco `dartpad` para um programa Dart ou Flutter completo que caiba
em um único arquivo, inclua `main()` e rode no navegador.
Quem lê pode editar o código e selecionar **Run** para executar o exemplo.
Use um bloco `dart` para trechos parciais ou exemplos que precisem de
arquivos extras do projeto, assets locais ou recursos de plataforma
não suportados.

### Declarar dependências {:#declare-dependencies}

Defina a opção `dependencies` em todo bloco `dartpad`,
mesmo que você sincronize o código com um [trecho de código][code excerpt].
O site usa essa opção para gerar o `pubspec.yaml` do projeto do DartPad.
Quando você mudar as dependências de um exemplo,
atualize a opção manualmente em cada bloco afetado.

Escreva as dependências como um mapa YAML entre aspas duplas.
Separe o nome de cada pacote do seu [descritor de pacote][package descriptor]
com dois-pontos e um espaço.
Para um programa Dart sem dependências de pacotes, use `dependencies="{}"`.

Em exemplos Flutter, inclua `flutter: {sdk: flutter}` e
cada pacote que o exemplo importa, como `material_ui` ou `cupertino_ui`.
O exemplo a seguir usa `material_ui` para exibir uma saudação.

````markdown
```dartpad title="Display a greeting with Flutter" dependencies="{flutter: {sdk: flutter}, material_ui: ^1.11.0}"
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    const MaterialApp(
      home: Scaffold(body: Center(child: Text('Hello, Flutter!'))),
    ),
  );
}
```
````

### Personalizar o DartPad incorporado {:#customize-the-embedded-dartpad}

Você também pode definir estas opções na linha de abertura do bloco de código.

`title`
: Dê a cada exemplo um título distinto e descritivo para que usuários de
  leitores de tela consigam diferenciar os exemplos de uma página.
  O padrão é `Runnable Flutter example`.

`height`
: Defina a altura em pixels com um número inteiro positivo,
  como `height="520"`.
  O padrão é 400 pixels.

`theme`
: Defina o tema inicial como `light` (o padrão) ou `dark`.
  Use `theme="auto"` para deixar o DartPad escolher o tema.

[code excerpt]: /contribute/docs/excerpts
[package descriptor]: {{site.dart-site}}/tools/pub/dependencies#package-descriptors
