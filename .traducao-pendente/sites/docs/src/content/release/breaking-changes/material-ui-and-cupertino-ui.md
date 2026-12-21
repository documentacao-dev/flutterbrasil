---
ia-translate: true
title: Migre para os pacotes independentes material_ui e cupertino_ui
description: >-
  As bibliotecas de design Material e Cupertino agora estão disponíveis como
  pacotes independentes, desacoplando os sistemas de design do SDK do Flutter.
---

{% render "docs/breaking-changes.md" %}

## Resumo {:#summary}

As bibliotecas de design Material e Cupertino agora estão disponíveis como
pacotes independentes: [`package:material_ui`][`package:material_ui`] e [`package:cupertino_ui`][`package:cupertino_ui`].
A partir do Flutter 3.47, os desenvolvedores puderam optar por esses pacotes antes da
depreciação formal das bibliotecas de design incluídas no framework no Flutter 3.50.

## Contexto {:#background}

Historicamente, as bibliotecas de widgets Material (`package:flutter/material.dart`)
e Cupertino (`package:flutter/cupertino.dart`) do Flutter eram incluídas
diretamente no SDK principal do Flutter.
Embora isso facilitasse o início com widgets com precisão de pixel,
incluir os sistemas de design no framework principal trazia vários desafios:

* Atualizações de widgets, correções de bugs e novos componentes estavam
  presos aos lançamentos trimestrais do SDK do Flutter.
* As contribuições e iterações nas bibliotecas de design avançavam mais devagar
  do que em pacotes Dart independentes.
* As aplicações não podiam atualizar as bibliotecas de design
  independentemente do engine e do framework.

Para resolver esses desafios, os sistemas de design agora estão desacoplados
do framework principal.
A partir do Flutter 3.47, a versão 1.0 dos pacotes independentes
`material_ui` e `cupertino_ui` é publicada no `pub.dev`.

Desacoplar os sistemas de design traz vários benefícios:

* **Ciclos de lançamento independentes**:
  os pacotes podem lançar correções de bugs, melhorias e novos componentes
  em seus próprios cronogramas (com lançamentos semanais previstos),
  sem exigir uma atualização completa do SDK do Flutter.
* **Contribuições mais rápidas**:
  membros da comunidade podem contribuir diretamente com as bibliotecas no
  repositório [`flutter/packages`][`flutter/packages`].
* **Núcleo neutro em estilo**:
  o desacoplamento prepara o terreno para um catálogo de widgets principais
  do Flutter neutro em estilo, facilitando a criação e a manutenção de
  sistemas de design customizados.

As contribuições para os pacotes Material e Cupertino dentro do SDK principal
foram congeladas a partir do Flutter 3.44.
As versões iniciais 1.0.0 de `package:material_ui` e `package:cupertino_ui`
correspondem ao código do framework congelado, para garantir uma transição sem interrupções.
As próximas versões dos pacotes usarão versionamento semântico para atualizações
de versão principal, secundária e de correção.
As bibliotecas de design do framework foram formalmente depreciadas no Flutter 3.50.

## Guia de migração {:#migration-guide}

Para migrar o seu projeto das bibliotecas de design do framework para os
pacotes independentes, você pode usar a ferramenta automatizada `dart fix`
ou fazer a migração manualmente.

### Migração automatizada com dart fix {:#automated-migration-with-dart-fix}

A forma mais rápida de migrar é usar a regra de correção `migrate_design_widgets`
com o `dart fix`:

```console
$ dart fix --apply --code=migrate_design_widgets
```

Esse comando atualiza automaticamente os seus imports de
`package:flutter/material.dart` e `package:flutter/cupertino.dart`
para os imports dos pacotes independentes correspondentes.

:::note
Se o `dart fix` não adicionar automaticamente os novos pacotes às
dependências do seu `pubspec.yaml`, adicione-os manualmente executando
`flutter pub add material_ui` ou `flutter pub add cupertino_ui`, conforme necessário.
:::

Execute o `dart fix` mais uma vez para garantir que todas as outras migrações
automatizadas sejam aplicadas e que os avisos do linter, como a ordenação
dos imports, sejam resolvidos.

#### Resolva imports ambíguos {:#resolve-ambiguous-imports}

`dart fix` adiciona os imports dos pacotes independentes,
mas não remove os imports existentes de
`package:flutter_localizations/flutter_localizations.dart`.
Como o `flutter_localizations` ainda exporta suas próprias classes depreciadas
`GlobalMaterialLocalizations` e `GlobalCupertinoLocalizations`,
importá-lo junto com `material_ui` ou `cupertino_ui` causa um erro
`ambiguous_import` onde quer que você as referencie.

Para corrigir o erro, remova o import de `flutter_localizations` dos
arquivos que não precisam mais dele.
Se um arquivo ainda usa `GlobalWidgetsLocalizations`
(que só o `flutter_localizations` exporta),
restrinja o import com `show`:

```dart
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
```

### Migração manual {:#manual-migration}

Para migrar manualmente, siga estes passos:

1.  Adicione os pacotes independentes às dependências do seu `pubspec.yaml`:

    ```console
    $ flutter pub add material_ui
    $ flutter pub add cupertino_ui
    ```

1.  Atualize os imports nos seus arquivos Dart para referenciar os novos pacotes.

    Código antes da migração:

    ```dart
    import 'package:flutter/cupertino.dart';
    import 'package:flutter/material.dart';
    ```

    Código após a migração:

    ```dart
    import 'package:cupertino_ui/cupertino_ui.dart';
    import 'package:material_ui/material_ui.dart';
    ```

### Ponte de compatibilidade {:#compatibility-bridge}

Durante a transição do ecossistema, o seu app pode depender de pacotes de terceiros
que ainda importam as bibliotecas legadas do framework
(`package:flutter/material.dart` ou `package:flutter/cupertino.dart`).

Para que o seu app migre imediatamente para os pacotes independentes, sem esperar
que todas as dependências sejam atualizadas, `material_ui` e `cupertino_ui`
oferecem utilitários de ponte de compatibilidade.
Envolva o seu app usando `MaterialUiCompatibilityBridge` dentro de
`MaterialApp.builder`:

```dart
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
        ),
      ),
      builder: (BuildContext context, Widget? child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
      home: const HomeScreen(),
    );
  }
}
```

:::note
`MaterialUiCompatibilityBridge` e `CupertinoUiCompatibilityBridge`
são ferramentas temporárias de migração, por isso são depreciadas por design e
disparam avisos `deprecated_member_use`.
Ignore o aviso com `// ignore: deprecated_member_use` enquanto
precisar da ponte e, depois, remova-a quando as suas dependências migrarem para os
pacotes independentes.
:::

#### Recursos e limitações da ponte {:#bridge-capabilities-and-limitations}

`MaterialUiCompatibilityBridge` injeta dados de tema e de localização
para baixo na árvore de widgets.
Isso permite que widgets filhos não migrados e dependências que leem o estado
de design a partir do contexto
(como `Theme.of(context)` ou `MaterialLocalizations.of(context)`)
continuem funcionando corretamente.

<<<<<<< pt
No entanto, a ponte de compatibilidade não consegue resolver incompatibilidades de tipos
quando uma dependência expõe, aceita ou retorna tipos do SDK do framework
em suas assinaturas públicas de API (por exemplo, ao passar um
`FloatingActionButtonLocation`, `ColorScheme` ou `TextTheme` como parâmetro
ou valor de retorno de callback).
Como o Dart impõe tipagem estática entre imports de pacotes distintos,
valores de `package:flutter/material.dart` não podem ser atribuídos a parâmetros
que esperam tipos de `package:material_ui`.
Dependências com acoplamento na assinatura da API devem ser migradas para o
pacote independente antes que o seu app possa passar tipos modernos para elas.
||||||| base_en
However, the compatibility bridge cannot resolve type mismatches
when a dependency exposes, accepts, or returns in-framework SDK types
in its public API signatures (such as passing a `FloatingActionButtonLocation`,
`ColorScheme`, or `TextTheme` as a parameter or callback return value).
Because Dart enforces static typing across distinct package imports,
values from `package:flutter/material.dart` cannot be assigned to parameters
expecting types from `package:material_ui`.
Dependencies with API-signature coupling must be migrated to the standalone
package before your application can pass modern types to them.
=======
##### API-signature coupling

The compatibility bridge cannot resolve type mismatches
when a dependency exposes, accepts, or returns in-framework SDK types
in its public API signatures (such as passing a `FloatingActionButtonLocation`,
`ColorScheme`, or `TextTheme` as a parameter or callback return value).
Because Dart enforces static typing across distinct package imports,
values from `package:flutter/material.dart` cannot be assigned to parameters
expecting types from `package:material_ui`.
Dependencies with API-signature coupling must be migrated to the standalone
package before your application can pass modern types to them.
>>>>>>> new_en

<<<<<<< pt
### Localizações desacopladas {:#decoupled-localizations}
||||||| base_en
### Decoupled localizations
=======
##### Missing ancestor widgets

The bridge also doesn't provide the ancestor widgets that
some unmigrated widgets look up in the tree.
After you migrate, your app's `Material`, `Scaffold`, and `ScaffoldMessenger`
come from `package:material_ui`, not `package:flutter/material.dart`.
Because Dart treats them as distinct classes, unmigrated widgets can't look up
these ancestors:

* `Material`: required by unmigrated widgets such as `InkWell`,
  `InkResponse`, `ListTile`, and `TextField`.
* `Scaffold`: required by unmigrated code that calls `Scaffold.of`.
* `ScaffoldMessenger`: required by unmigrated code that calls
  `ScaffoldMessenger.of`.

For example, a dependency that builds an `InkWell` from
`package:flutter/material.dart` fails in debug mode with a
"No Material widget found" error, even with the bridge in place.

To work around a missing `Material` ancestor, wrap the unmigrated widget
in a transparent `Material` from `package:flutter/material.dart`:

```dart
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';
import 'package:some_legacy_package/some_legacy_package.dart';

// ...
legacy.Material(
  type: legacy.MaterialType.transparency,
  child: LegacyPackageWidget(),
)
```

Wrap each unmigrated widget individually, rather than wrapping your whole app.
Unmigrated widgets draw their ink effects on the nearest
`Material` from `package:flutter/material.dart`.
If that `Material` sits above your app, opaque surfaces between it and
the widget, such as a `Scaffold` background, cover those effects.

There isn't a drop-in workaround for `Scaffold.of` or `ScaffoldMessenger.of`.
Wrapping the widget in a legacy `Scaffold` creates a separate scaffold
instead of connecting to your app's `Scaffold`.
It also doesn't provide a `ScaffoldMessenger`,
so `ScaffoldMessenger.of` still fails.
Wrapping the widget in a legacy `ScaffoldMessenger` doesn't help either,
because it can only show snack bars and banners on
legacy `Scaffold` widgets, not on your app's `material_ui` `Scaffold`.
Instead, upgrade to a version of the dependency that
uses `package:material_ui`.

:::warning
Test your migrated screens in debug mode.
Most missing-ancestor checks, such as "No Material widget found" and
"No ScaffoldMessenger widget found", are debug assertions that release builds
skip.
In release builds, an affected widget often doesn't fail until a user
interacts with it, throwing a generic
"Null check operator used on a null value" error on tap.
:::

### Decoupled localizations
>>>>>>> new_en

Como parte dessa transição, o `flutter_localizations` deixou de ser incluído
para os componentes de design.
Os delegates de localização e as strings traduzidas para os widgets Material e Cupertino
agora ficam diretamente em `package:material_ui` e `package:cupertino_ui`.

Código antes da migração:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// ...
MaterialApp(
  localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
    GlobalCupertinoLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  // ...
);
```

Código após a migração:

```dart
import 'package:material_ui/material_ui.dart';

// ...
MaterialApp(
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  // ...
);
```

Definir `localizationsDelegates` como `GlobalMaterialLocalizations.delegates`
inclui automaticamente também os delegates de Cupertino e de Widgets,
simplificando a configuração de localização.

#### Localizações para CupertinoApp {:#localizations-for-cupertinoapp}

Se o seu app é construído com `CupertinoApp` e usa apenas widgets Cupertino,
use `GlobalCupertinoLocalizations.delegates` de `package:cupertino_ui`,
que inclui os delegates de Cupertino e de Widgets.

Se o seu `CupertinoApp` também usa widgets Material de
`package:material_ui`, use `GlobalMaterialLocalizations.delegates`.
`GlobalCupertinoLocalizations.delegates` não inclui um delegate de
`MaterialLocalizations`, e, diferente do `MaterialApp`, o
`CupertinoApp` não adiciona um por padrão.
Sem ele, os widgets Material falham com o erro
"No MaterialLocalizations found".

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

// ...
CupertinoApp(
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  // ...
);
```

#### Apps que usam gen-l10n {:#apps-that-use-gen-l10n}

<<<<<<< pt
No Flutter 3.50, o `flutter gen-l10n` ainda importa
`package:flutter_localizations/flutter_localizations.dart` no
`app_localizations.dart` e monta
`AppLocalizations.localizationsDelegates` com os delegates depreciados.

Em apps que usam `material_ui` ou `cupertino_ui`, isso causa dois problemas:

* O `flutter analyze` reporta avisos `deprecated_member_use` no
  arquivo gerado.
* Os delegates depreciados não fornecem o `MaterialLocalizations` do
  `material_ui` nem o `CupertinoLocalizations` do `cupertino_ui`.
  O inglês continua funcionando, porque `MaterialApp` e `CupertinoApp` usam
  delegates padrão somente em inglês, mas outros idiomas falham em tempo de
  execução se você usar `AppLocalizations.localizationsDelegates`.

Até que a [Issue 191072][Issue 191072] ([PR 194500][PR 194500]) chegue a uma
versão estável, você pode contornar os dois problemas:
||||||| base_en
In Flutter 3.50, `flutter gen-l10n` still imports
`package:flutter_localizations/flutter_localizations.dart` in
`app_localizations.dart` and builds
`AppLocalizations.localizationsDelegates` with the deprecated delegates.

In apps using `material_ui` or `cupertino_ui`, this causes two issues:

* `flutter analyze` reports `deprecated_member_use` warnings on the
  generated file.
* The deprecated delegates don't provide `material_ui`'s
  `MaterialLocalizations` or `cupertino_ui`'s `CupertinoLocalizations`.
  English still works because `MaterialApp` and `CupertinoApp` fall back
  to English-only default delegates, but non-English locales fail at
  runtime if you use `AppLocalizations.localizationsDelegates`.

Until [Issue 191072][] ([PR 194500][]) lands in a stable release,
you can work around both issues:
=======
Starting in Flutter 3.50.2 ([PR 194500][]), `flutter gen-l10n` checks
your `pubspec.yaml` dependencies and generates
`AppLocalizations.localizationsDelegates` using `material_ui` or
`cupertino_ui` automatically.
After migrating your dependencies, re-run `flutter gen-l10n` (or
`flutter pub get`) to regenerate `app_localizations.dart`.

In Flutter 3.50.0 and 3.50.1, `flutter gen-l10n` still imports
`package:flutter_localizations/flutter_localizations.dart` and builds
`AppLocalizations.localizationsDelegates` with the deprecated delegates
([Issue 191072][]).
In apps using `material_ui` or `cupertino_ui`, this causes
`deprecated_member_use` warnings on the generated file.
Non-English locales also fail at runtime if you use
`AppLocalizations.localizationsDelegates`, because `MaterialApp` and
`CupertinoApp` fall back to English-only default delegates.

Upgrade to Flutter 3.50.2 or later to resolve both issues.
If you can't upgrade right away, you can work around them in
Flutter 3.50.0 and 3.50.1:
>>>>>>> new_en

1.  Em vez de `AppLocalizations.localizationsDelegates`,
    monte a lista de delegates com `AppLocalizations.delegate` e
    `GlobalMaterialLocalizations.delegates` (ou
    `GlobalCupertinoLocalizations.delegates` para um app somente Cupertino):

    ```dart
    import 'package:material_ui/material_ui.dart';

    import 'l10n/app_localizations.dart';

    // ...
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // ...
    );
    ```

1.  Adicione um `header` ao `l10n.yaml` e execute novamente o `flutter gen-l10n`
    para ignorar os avisos de depreciação nos arquivos gerados:

    ```yaml title="l10n.yaml"
    header: '// ignore_for_file: deprecated_member_use'
    ```

<<<<<<< pt
    Remova esse header quando você atualizar para uma versão do Flutter
    que inclua a correção do `gen-l10n`.
||||||| base_en
    Remove this header once you upgrade to a Flutter release
    that includes the `gen-l10n` fix.
=======
    Remove this header once you upgrade to Flutter 3.50.2 or later.
>>>>>>> new_en

### Orientações para autores de pacotes {:#guidance-for-package-authors}

Se você mantém um pacote de código aberto ou um plugin no ecossistema Flutter,
migrar para `package:material_ui` ou `package:cupertino_ui` introduz
uma quebra de compatibilidade para os consumidores que não atualizaram suas dependências.
Embora os símbolos e os nomes das classes permaneçam os mesmos,
eles passam a ser referenciados a partir de uma biblioteca totalmente nova.
Trate essa migração como um incremento de versão principal do seu pacote.

<<<<<<< pt
## Linha do tempo {:#timeline}
||||||| base_en
## Timeline
=======
In your changelog, point developers who haven't migrated yet to
[Using migrated dependencies in an unmigrated app][].

### Using migrated dependencies in an unmigrated app

If your app still uses `package:flutter/material.dart` and you upgrade a
dependency to a version that uses `package:material_ui`,
the dependency's widgets can't find the `MaterialLocalizations`, `Theme`,
or ancestor widgets your app provides.
The two libraries define separate Dart classes, and
`MaterialUiCompatibilityBridge` only works in a migrated app,
so it doesn't help in this direction.

You might run into the following issues:

* **Missing localizations**:
  any `material_ui` widget or function (such as `showDialog`) that calls
  `MaterialLocalizations.of` fails.
  Debug builds report a "No MaterialLocalizations found" error.
  Release builds skip that check and throw a generic
  "Null check operator used on a null value" error instead.
* **Default theme**:
  `material_ui` widgets ignore your app's theme and fall back to the
  default light Material 3 theme instead.
  No error is reported, so colors, shapes, and text styles can quietly
  clash with your app (especially in dark mode).
* **Missing ancestor widgets**:
  inline `material_ui` widgets such as `InkWell`, `ListTile`, and `TextField`
  can't find a `Material` ancestor, and calls to `Scaffold.of` or
  `ScaffoldMessenger.of` can't find the legacy `Scaffold` or
  `ScaffoldMessenger` in your app.

If a dependency only shows its UI conditionally
(such as an update prompt or error dialog),
these failures are easy to miss during testing.

To fix this completely, [migrate your app](#migration-guide),
or stay on the dependency's previous major version until you're ready.
If you need to upgrade the dependency before migrating your app,
you can prevent the localization crash by adding `material_ui`'s
localization delegates to your `MaterialApp`.
Add `material_ui` with `flutter pub add material_ui`,
then import it with a prefix to avoid conflicts with
`package:flutter/material.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart' as material_ui;

// ...
MaterialApp(
  localizationsDelegates: [
    // List the delegates your app already uses first.
    ...material_ui.GlobalMaterialLocalizations.delegates,
  ],
  // ...
);
```

This workaround only prevents the localization crash.
Widgets from the migrated dependency still use the default `material_ui` theme,
and widgets that look up a `Material`, `Scaffold`, or `ScaffoldMessenger`
ancestor still fail until you migrate your app.

If your app uses `CupertinoApp` from `package:flutter/cupertino.dart`
and a dependency migrates to `package:cupertino_ui`,
the same mismatch applies to `CupertinoLocalizations` and `CupertinoTheme`.
Use `GlobalCupertinoLocalizations.delegates` from `package:cupertino_ui`
as the equivalent localization workaround.

## Timeline
>>>>>>> new_en

Incluído na versão: 3.49.0-1.0.pre-295<br>
Na versão estável: 3.50

## Referências {:#references}

Documentação do pacote:

* [`package:material_ui`][`package:material_ui`]
* [`package:cupertino_ui`][`package:cupertino_ui`]

Issues relevantes:

* [Issue 191448][Issue 191448]
* [Issue 191072][Issue 191072]

PRs relevantes:

* [PR 192957][PR 192957]
* [PR 194500][PR 194500]

Posts do blog e anúncios relevantes:

* [O que há de novo no Flutter 3.47][What's new in Flutter 3.47]
* [O congelamento de código do Material e do Cupertino no Flutter][Flutter's Material and Cupertino code freeze]

Mudanças relacionadas em `package:material_ui`:

* [Adicionado enabled ao DropdownButtonFormField e onChanged tornado opcional][Added enabled to DropdownButtonFormField and made onChanged optional]

[Added enabled to DropdownButtonFormField and made onChanged optional]: /release/breaking-changes/dropdownbuttonformfield-enabled-parameter
[`flutter/packages`]: {{site.repo.packages}}
[Issue 191448]: {{site.repo.flutter}}/issues/191448
[Issue 191072]: {{site.repo.flutter}}/issues/191072
[PR 192957]: {{site.repo.flutter}}/pull/192957
[PR 194500]: {{site.repo.flutter}}/pull/194500
[`package:cupertino_ui`]: {{site.pub-pkg}}/cupertino_ui
[`package:material_ui`]: {{site.pub-pkg}}/material_ui
[Using migrated dependencies in an unmigrated app]: #using-migrated-dependencies-in-an-unmigrated-app
[Flutter's Material and Cupertino code freeze]: {{site.main-url}}/blog/flutters-material-and-cupertino-code-freeze
[What's new in Flutter 3.47]: {{site.main-url}}/blog/whats-new-in-flutter-3-47
