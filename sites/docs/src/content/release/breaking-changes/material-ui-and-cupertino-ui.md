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

##### Acoplamento na assinatura da API {:#api-signature-coupling}

A ponte de compatibilidade não consegue resolver incompatibilidades de tipos
quando uma dependência expõe, aceita ou retorna tipos do SDK do framework
em suas assinaturas públicas de API (por exemplo, ao passar um
`FloatingActionButtonLocation`, `ColorScheme` ou `TextTheme` como parâmetro
ou valor de retorno de callback).
Como o Dart impõe tipagem estática entre imports de pacotes distintos,
valores de `package:flutter/material.dart` não podem ser atribuídos a parâmetros
que esperam tipos de `package:material_ui`.
Dependências com acoplamento na assinatura da API devem ser migradas para o
pacote independente antes que o seu app possa passar tipos modernos para elas.

##### Widgets ancestrais ausentes {:#missing-ancestor-widgets}

A ponte também não fornece os widgets ancestrais que
alguns widgets não migrados procuram na árvore.
Depois que você migrar, o `Material`, o `Scaffold` e o `ScaffoldMessenger`
do seu app vêm de `package:material_ui`, e não de `package:flutter/material.dart`.
Como o Dart trata essas classes como distintas, widgets não migrados não conseguem
encontrar esses ancestrais:

* `Material`: exigido por widgets não migrados, como `InkWell`,
  `InkResponse`, `ListTile` e `TextField`.
* `Scaffold`: exigido por código não migrado que chama `Scaffold.of`.
* `ScaffoldMessenger`: exigido por código não migrado que chama
  `ScaffoldMessenger.of`.

Por exemplo, uma dependência que cria um `InkWell` a partir de
`package:flutter/material.dart` falha no modo debug com o erro
"No Material widget found", mesmo com a ponte no lugar.

Para contornar a falta de um ancestral `Material`, envolva o widget não migrado
em um `Material` transparente de `package:flutter/material.dart`:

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

Envolva cada widget não migrado individualmente, em vez de envolver o app inteiro.
Widgets não migrados desenham seus efeitos de ink no `Material` mais próximo
de `package:flutter/material.dart`.
Se esse `Material` estiver acima do seu app, superfícies opacas entre ele e o
widget, como o fundo de um `Scaffold`, cobrem esses efeitos.

Não existe uma solução pronta para `Scaffold.of` ou `ScaffoldMessenger.of`.
Envolver o widget em um `Scaffold` legado cria um scaffold separado, em vez de se
conectar ao `Scaffold` do seu app.
Ele também não fornece um `ScaffoldMessenger`, então `ScaffoldMessenger.of`
continua falhando.
Envolver o widget em um `ScaffoldMessenger` legado também não ajuda, porque ele
só consegue mostrar snack bars e banners em `Scaffold` legados, e não no
`Scaffold` do `material_ui` do seu app.
Em vez disso, atualize para uma versão da dependência que use `package:material_ui`.

:::warning
Teste suas telas migradas no modo debug.
A maioria das verificações de ancestral ausente, como "No Material widget found" e
"No ScaffoldMessenger widget found", são asserções de debug que builds de release
ignoram.
Em builds de release, um widget afetado muitas vezes não falha até que o usuário
interaja com ele, lançando um erro genérico
"Null check operator used on a null value" ao tocar.
:::

### Localizações desacopladas {:#decoupled-localizations}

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

A partir do Flutter 3.50.2 ([PR 194500][PR 194500]), o `flutter gen-l10n` verifica
as dependências do seu `pubspec.yaml` e gera
`AppLocalizations.localizationsDelegates` usando `material_ui` ou
`cupertino_ui` automaticamente.
Depois de migrar as dependências, execute novamente o `flutter gen-l10n` (ou o
`flutter pub get`) para regenerar o `app_localizations.dart`.

No Flutter 3.50.0 e 3.50.1, o `flutter gen-l10n` ainda importa
`package:flutter_localizations/flutter_localizations.dart` e monta
`AppLocalizations.localizationsDelegates` com os delegates depreciados
([Issue 191072][Issue 191072]).
Em apps que usam `material_ui` ou `cupertino_ui`, isso causa avisos
`deprecated_member_use` no arquivo gerado.
Outros idiomas também falham em tempo de execução se você usar
`AppLocalizations.localizationsDelegates`, porque `MaterialApp` e
`CupertinoApp` usam delegates padrão somente em inglês.

Atualize para o Flutter 3.50.2 ou posterior para resolver os dois problemas.
Se você não puder atualizar agora, pode contornar os problemas no Flutter 3.50.0
e 3.50.1:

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

    Remova esse header quando você atualizar para o Flutter 3.50.2 ou posterior.

### Orientações para autores de pacotes {:#guidance-for-package-authors}

Se você mantém um pacote de código aberto ou um plugin no ecossistema Flutter,
migrar para `package:material_ui` ou `package:cupertino_ui` introduz
uma quebra de compatibilidade para os consumidores que não atualizaram suas dependências.
Embora os símbolos e os nomes das classes permaneçam os mesmos,
eles passam a ser referenciados a partir de uma biblioteca totalmente nova.
Trate essa migração como um incremento de versão principal do seu pacote.

No seu changelog, indique aos desenvolvedores que ainda não migraram a
[Usando dependências migradas em um app não migrado][Using migrated dependencies in an unmigrated app].

### Usando dependências migradas em um app não migrado {:#using-migrated-dependencies-in-an-unmigrated-app}

Se o seu app ainda usa `package:flutter/material.dart` e você atualiza uma
dependência para uma versão que usa `package:material_ui`, os widgets da
dependência não conseguem encontrar o `MaterialLocalizations`, o `Theme` ou os
widgets ancestrais que o seu app fornece.
As duas bibliotecas definem classes Dart separadas, e o
`MaterialUiCompatibilityBridge` só funciona em um app migrado, então ele não
ajuda nesse sentido.

Você pode encontrar os seguintes problemas:

* **Localizações ausentes**:
  qualquer widget ou função do `material_ui` (como `showDialog`) que chame
  `MaterialLocalizations.of` falha.
  Builds de debug relatam o erro "No MaterialLocalizations found".
  Builds de release ignoram essa verificação e lançam um erro genérico
  "Null check operator used on a null value".
* **Tema padrão**:
  widgets do `material_ui` ignoram o tema do seu app e usam o tema padrão
  claro do Material 3.
  Nenhum erro é reportado, então cores, formas e estilos de texto podem entrar
  em conflito com o seu app discretamente (especialmente no modo escuro).
* **Widgets ancestrais ausentes**:
  widgets inline do `material_ui`, como `InkWell`, `ListTile` e `TextField`,
  não conseguem encontrar um ancestral `Material`, e chamadas a `Scaffold.of` ou
  `ScaffoldMessenger.of` não conseguem encontrar o `Scaffold` ou o
  `ScaffoldMessenger` legados do seu app.

Se uma dependência mostra a UI só condicionalmente
(como um aviso de atualização ou um diálogo de erro), essas falhas são fáceis de
passar despercebidas nos testes.

Para corrigir isso por completo, [migre seu app](#migration-guide) ou continue
na versão principal anterior da dependência até estar pronto.
Se você precisar atualizar a dependência antes de migrar seu app, pode evitar o
crash de localização adicionando os delegates de localização do `material_ui`
ao seu `MaterialApp`.
Adicione o `material_ui` com `flutter pub add material_ui` e depois importe-o com
um prefixo para evitar conflitos com `package:flutter/material.dart`:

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

Esta solução alternativa só evita o crash de localização.
Widgets da dependência migrada continuam usando o tema padrão do `material_ui`,
e widgets que procuram um ancestral `Material`, `Scaffold` ou
`ScaffoldMessenger` continuam falhando até que você migre seu app.

Se o seu app usa `CupertinoApp` de `package:flutter/cupertino.dart` e uma
dependência migra para `package:cupertino_ui`, o mesmo desencontro vale para
`CupertinoLocalizations` e `CupertinoTheme`.
Use `GlobalCupertinoLocalizations.delegates` de `package:cupertino_ui` como a
solução equivalente para as localizações.

## Linha do tempo {:#timeline}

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
