---
title: Indicadores de progresso Material 3 atualizados
description: >-
  Os widgets `LinearProgressIndicator` e `CircularProgressIndicator`
  foram atualizados para corresponder às especificações de Design Material 3.
ia-translate: true
---

{% render "docs/breaking-changes.md" %}

## Resumo {:#summary}

Os `LinearProgressIndicator` e `CircularProgressIndicator` foram
atualizados para corresponder às especificações de Design Material 3.

As mudanças em `LinearProgressIndicator` incluem uma lacuna entre
as trilhas ativa e inativa, um indicador de parada e cantos arredondados.
As mudanças em `CircularProgressIndicator` incluem uma lacuna entre
as trilhas ativa e inativa, e extremidade de traço arredondada.

## Contexto {:#context}

As especificações de Design Material 3 para `LinearProgressIndicator` e
`CircularProgressIndicator` foram atualizadas em dezembro de 2023.

Para optar pelas especificações de design de 2024,
defina as flags `LinearProgressIndicator.year2023` e
`CircularProgressIndicator.year2023` como `false`.
Isso é feito para garantir que apps existentes não sejam afetadas pela
especificação de design atualizada.

## Descrição da mudança {:#description-of-change}

Os widgets `LinearProgressIndicator` e `CircularProgressIndicator` têm cada um
uma flag `year2023` que pode ser definida como `false` para
optar pela especificação de design atualizada.
O valor padrão para a flag `year2023` é `true`, o que significa que
os indicadores de progresso usam a especificação de design de 2023.

Quando [`LinearProgressIndicator.year2023`][] é definido como `false`,
o indicador de progresso tem lacunas entre trilhas ativa e inativa,
um indicador de parada e cantos arredondados.
Se o `LinearProgressIndicator` é indeterminado,
o indicador de parada não é mostrado.

Quando [`CircularProgressIndicator.year2023`][] é definido como `false`,
o indicador de progresso tem uma lacuna na trilha e extremidade de traço arredondada.

## Guia de migração {:#migration-guide}

Para optar pela especificação de design atualizada para o `LinearProgressIndicator`,
defina a flag `year2023` como `false`:

```dart highlightLines=2
LinearProgressIndicator(
  year2023: false,
  value: 0.5,
),
```

Para atualizar sua aplicação inteira para usar o design atualizado de `LinearProgressIndicator`,
defina a propriedade `ProgressIndicatorThemeData.year2023` como `false` no seu
`MaterialApp`:

```dart highlightLines=2
return MaterialApp(
  theme: ThemeData(progressIndicatorTheme: const ProgressIndicatorThemeData(year2023: false)),
        // ...
        LinearProgressIndicator(
          year2023: false,
          value: 0.5,
        ),
        // ...
```

Para optar pela especificação de design atualizada para o `CircularProgressIndicator`,
defina a flag `year2023` como `false`:

```dart highlightLines=2
CircularProgressIndicator(
  year2023: false,
  value: 0.5,
),
```

Para atualizar sua aplicação inteira para usar o design atualizado de `CircularProgressIndicator`,
defina a propriedade `ProgressIndicatorThemeData.year2023` como `false` no seu
`MaterialApp`:

```dart highlightLines=2
return MaterialApp(
  theme: ThemeData(progressIndicatorTheme: const ProgressIndicatorThemeData(year2023: false)),
        // ...
        CircularProgressIndicator(
          year2023: false,
          value: 0.5,
        ),
        // ...
```

## Cronograma {:#timeline}

Incluído na versão: 3.28.0-0.1.pre<br>
Na versão estável: 3.29

## Referências {:#references}

Documentação da API:

- [`LinearProgressIndicator`][]
- [`CircularProgressIndicator`][]
- [`LinearProgressIndicator.year2023`][]
- [`CircularProgressIndicator.year2023`][]

Issues relevantes:

- [Update both `ProgressIndicator` for Material 3 redesign][]

PRs relevantes:

- [Update Material 3 `LinearProgressIndicator` for new visual style][]
- [Update Material 3 `CircularProgressIndicator` for new visual style][]

[`LinearProgressIndicator`]: {{site.material_ui}}/LinearProgressIndicator-class.html
[`CircularProgressIndicator`]: {{site.material_ui}}/CircularProgressIndicator-class.html
[`LinearProgressIndicator.year2023`]: {{site.material_ui}}/LinearProgressIndicator/year2023.html
[`CircularProgressIndicator.year2023`]: {{site.material_ui}}/CircularProgressIndicator/year2023.html
[Update both `ProgressIndicator` for Material 3 redesign]: {{site.repo.flutter}}/issues/141340
[Update Material 3 `LinearProgressIndicator` for new visual style]: {{site.repo.flutter}}/pull/154817
[Update Material 3 `CircularProgressIndicator` for new visual style]: {{site.repo.flutter}}/pull/158104
