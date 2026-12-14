---
ia-translate: true
title: O Flutter Gradle Plugin usa a Variant API do Android Gradle Plugin
description: >-
  O Flutter Gradle Plugin configura builds Android pela Variant API pública do
  AGP, em vez dos callbacks de variantes legados.
  Veja o que mudou no Flutter 3.50 e se o seu build Android precisa de
  atualizações.
---

{% render "docs/breaking-changes.md" %}

## Resumo {:#summary}

A partir do Flutter 3.50, o Flutter Gradle Plugin configura os builds Android
pela [Variant API][Variant API] do Android Gradle Plugin (AGP), em vez de usar
`android.applicationVariants`.
Isso destrava o build com o [novo DSL do AGP][new AGP DSL]
(`android.newDsl=true`), e a maioria dos projetos não precisa de mudanças.

Antes de atualizar, confira se o projeto usa
[versões do Flutter 3.50 compatíveis][min-versions]
(Gradle 9.3.1, AGP 9.1.1 e Kotlin Gradle plugin 2.4.10, se ele estiver
aplicado).
Os builds padrão de `flutter run`, APK, app bundle, AAR e add-to-app geram as
mesmas saídas, nos mesmos caminhos de arquivo.
Como o Flutter 3.50 ainda usa `android.newDsl=false` por padrão, a maioria dos
scripts `applicationVariants` existentes continua funcionando sem mudanças.
As principais exceções são scripts que calculam códigos de versão customizados
para `--split-per-abi` ou que buscam diretamente as tasks Gradle do Flutter.

:::important Use o Flutter 3.50.1 ou posterior
Atualize direto para o Flutter 3.50.1 ou posterior.
Essa versão corrige três regressões no Android que a 3.50.0 trouxe:

| Regressão da 3.50.0 | Sintoma | Issue |
| :--- | :--- | :--- |
| Falha de build type em plugins | Definir `applicationIdSuffix`, `isShrinkResources`, `buildConfigField` ou `resValue` nos build types `profile` ou customizados quebrava plugins com `Library projects cannot set applicationIdSuffix` ou `Resource shrinker cannot be used for libraries`. | [Issue 196412][Issue 196412], [Issue 196696][Issue 196696] |
| Offsets de ABI do manifest ignorados | `flutter build apk --split-per-abi` ignorava os offsets de `versionCode` por ABI quando o `android:versionCode` estava definido apenas em `src/main/AndroidManifest.xml`. | [Issue 196559][Issue 196559] |
| Assets ocultos omitidos | Builds Android descartavam arquivos de asset com prefixo de ponto (como `.env`) e diretórios de asset com prefixo de underscore. | [Issue 196444][Issue 196444] |

A partir da 3.50.1, builds com `--split-per-abi` também falham quando o
`android {}` não define `versionCode` e o manifest principal não define um
`android:versionCode` decimal positivo de 32 bits, ou quando somar o offset da
ABI estoura o limite.
Se isso acontecer, consulte
[Corrigir erros de código de versão do split-per-ABI][vc-split].
:::

### Verifique se seu app precisa de atualizações {:#check-whether-your-app-needs-updates}

Se algum dos casos abaixo corresponder ao seu projeto ou aos erros do build, vá
direto para a seção correspondente.
Se nenhum se aplicar, seu app não precisa de mudanças de migração para o
Flutter 3.50.

#### Códigos de versão do split-per-ABI {:#split-per-abi-version-codes}

- Seu script Gradle calcula códigos de versão customizados em callbacks de
  variantes, ou apresenta erros de `resolveManifestVersionCode` ou
  `CircularEvaluationException`:
  consulte [Customizar códigos de versão em scripts de build Gradle][vc-custom].
- `--split-per-abi` falha com erro de `versionCode` ausente ou com dependência
  circular em `resolveManifestVersionCode<Variant>`:
  consulte [Corrigir erros de código de versão do split-per-ABI][vc-split].

#### Padrões de build incomuns {:#uncommon-build-patterns}

A maioria dos apps não usa esses padrões. Pule as seções abaixo, a menos que
seus scripts Gradle ou seus logs de erro correspondam:

- Definir `outputFileName`, copiar APKs gerados ou ter erros que mencionam
  `SingleArtifact.APK`:
  consulte [Renomear, copiar ou transformar saídas de APK][apk-outputs].
- `UnknownTaskException` ou `ClassCastException` em `copyFlutterAssets<Variant>`,
  ou leitura dos diretórios intermediários `merge<Variant>Assets`:
  consulte [Configurar tasks Gradle do Flutter em scripts de build][flutter-tasks].
- Avisos sobre `flutter.hostAppProjectName`, build types customizados no app
  host ou `flutter build aar --flavor`:
  consulte [Atualizar projetos add-to-app e builds de AAR][add-to-app].
- Testar `android.newDsl=true` antecipadamente:
  consulte [Ativar o novo DSL do AGP antecipadamente][opt-in].

### Para autores de plugins {:#for-plugin-authors}

Se você mantém um plugin Android que usa APIs de variantes legadas ou que
referencia as tasks Gradle do Flutter, pule as seções de apps e vá direto para
[Migrar plugins Android][plugins].

## Contexto {:#background}

O AGP 9 ativa o novo DSL por padrão e marca como obsoletas as APIs de variantes
legadas, que não ficam disponíveis quando `android.newDsl=true` está definido.
No [roadmap do AGP 10][AGP migration timeline], essas APIs legadas e a opção de
sair com `android.newDsl=false` estão previstas para remoção.
Mover o Flutter Gradle Plugin para `androidComponents.onVariants` prepara o
Flutter para o novo DSL e para o AGP 10.

## Guia de migração {:#migration-guide}

Os exemplos abaixo usam o Kotlin DSL (`build.gradle.kts`), mas a mesma
[Variant API][Variant API] do AGP funciona em arquivos `build.gradle` do
Groovy.
No Groovy, acrescente `.INSTANCE` às referências de objetos Kotlin (por
exemplo, `SingleArtifact.APK.INSTANCE`).

### Customizar códigos de versão em scripts de build Gradle {:#customize-version-codes-in-gradle-build-scripts}

No Flutter 3.47 e anteriores, o Flutter aplicava os offsets por ABI definindo
`output.versionCodeOverride` dentro de `applicationVariants`.
Isso deixava `variant.versionCode` intacto, então os callbacks customizados do
app ainda viam o número base sem offset.
No Flutter 3.50, o Flutter grava o offset de cada ABI diretamente em
`output.versionCode` dentro de `androidComponents.onVariants`.
Como o plugin do Flutter é aplicado em `plugins {}` antes do restante do script
de build ser executado, seus callbacks rodam depois dos do Flutter.
Por isso, ler `output.versionCode` ou o `variant.versionCode` legado retorna o
valor que já tem o offset do Flutter (`abiOffset * 1000 + versionCode`, em que
`abiOffset` é 1 para `armeabi-v7a`, 2 para `arm64-v8a` e 4 para `x86_64`).

Isso é fácil de passar despercebido, porque scripts que somam ou multiplicam
esse valor geram códigos de versão inflados sem avisar.
Multiplicar um valor que já tem offset (por exemplo, por `1000` ou `10000`)
também pode estourar um inteiro com sinal de 32 bits (`2.147.483.647`), o que
faz o build falhar ou gera um código inválido.
Mesmo quando o resultado cabe em 32 bits, o Google Play trata números maiores
como atualizações válidas.
Assim, uma fórmula errada pode ir para produção sem erro, e depois você não
consegue voltar à numeração pretendida, porque o Play rejeita valores de
`versionCode` menores.

Uma forma rápida de verificar seu app é gerar APKs de release com
`--split-per-abi` e o mesmo `--build-number` no Flutter 3.47 e no 3.50, e
depois compará-los com o `apkanalyzer`:

```bash
apkanalyzer manifest version-code build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

Se o Flutter 3.50 gerar um código maior que o 3.47, ou se o Gradle falhar com
`resolveManifestVersionCode` ou `CircularEvaluationException`, atualize seu
script de build.

Em vez de ler ou mapear `output.versionCode` ou o `variant.versionCode` legado,
calcule seus códigos customizados a partir de uma base que você controla (como
`flutter.versionCode`, o código de versão de um flavor ou um `Provider` do seu
próprio Gradle).

Por exemplo, um bloco `applicationVariants` legado típico tem este formato:

```groovy title="<flutter-project>/android/app/build.gradle"
def abiCodes = ['armeabi-v7a': 1, 'arm64-v8a': 2, 'x86_64': 4]

android.applicationVariants.all { variant ->
    variant.outputs.each { output ->
        def abiOffset = abiCodes.get(output.getFilter(OutputFile.ABI))
        if (abiOffset != null) {
            output.versionCodeOverride = abiOffset * 1000 + variant.versionCode * 10000
        }
    }
}
```

Substitua-o por um bloco `androidComponents.onVariants` que calcula diretamente
a partir de `flutter.versionCode`.
Coloque o import no topo do `build.gradle.kts` e adicione `androidComponents {}`
ao lado de `android {}`:

```kotlin title="<flutter-project>/android/app/build.gradle.kts"
import com.android.build.api.variant.FilterConfiguration

val abiCodes = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 4)

android {
    defaultConfig {
        // Set a DSL versionCode so manifest resolution isn't needed.
        versionCode = flutter.versionCode
    }
}

androidComponents {
    onVariants(selector().all()) { variant ->
        variant.outputs.forEach { output ->
            // Read the ABI filter from AGP's public Variant API.
            val abi = output.filters
                .find { it.filterType == FilterConfiguration.FilterType.ABI }
                ?.identifier
            // Skip non-split builds and universal APK outputs (abi == null).
            val abiOffset = abiCodes[abi] ?: return@forEach
            // Compute from flutter.versionCode instead of output.versionCode.
            output.versionCode.set(abiOffset * 1000 + flutter.versionCode * 10000)
        }
    }
}
```

Antes de publicar, rode `apkanalyzer manifest version-code` de novo para
confirmar que os números seguem a sequência esperada.

<details>
<summary><strong>Detalhes técnicos: erros de configuração e cálculo com offset duplo</strong></summary>

Ler ou mapear códigos de versão de variantes também pode falhar na fase de
configuração:

- Em builds de split-per-ABI que usam só o manifest, `output.versionCode.get()`
  e `output.versionCode.orNull` falham com o erro "Querying the mapped value"
  em `resolveManifestVersionCode<Variant>`.
- Mapear `output.versionCode` sobre si mesmo (por exemplo,
  `output.versionCode.set(output.versionCode.map { it + 1 })`) gera
  `CircularEvaluationException`.
- Desligar `android.compatibility.enableLegacyApi` bloqueia leituras de
  `output.versionCode` na configuração, mesmo quando o `defaultConfig` define um
  código de versão.

Quando um build não migrado funciona, a conta sai errada mesmo assim.
Por exemplo, com build number 42, o `variant.versionCode` legado reutiliza um
único valor que o AGP escolhe de uma saída de ABI (1042 vindo de
`armeabi-v7a`), então todas as ABIs partem de 1042.
Em `onVariants`, `output.versionCode` retorna o offset de cada ABI (1042, 2042
ou 4042).
Usando a fórmula `abiOffset * 1000 + versionCode * 10000` acima, veja como os
valores esperados se comparam com os valores inflados quando um script lê
`variant.versionCode` ou `output.versionCode` em vez de `flutter.versionCode`:

| ABI (offset) | Esperado (`flutter.versionCode`) | Não migrado (`variant.versionCode`) | Offset duplo (`output.versionCode`) |
| :--- | :--- | :--- | :--- |
| `armeabi-v7a` (1) | 421000 | 10421000 | 10421000 |
| `arm64-v8a` (2) | 422000 | 10422000 | 20422000 |
| `x86_64` (4) | 424000 | 10424000 | 40424000 |

</details>

### Corrigir erros de código de versão do split-per-ABI {:#fix-split-per-abi-version-code-errors}

A partir do Flutter 3.50.1, `--split-per-abi` exige um `versionCode` base
decimal positivo para que o Flutter calcule os offsets por ABI.
Se o `android {}` não define `versionCode` e o manifest principal não define um
`android:versionCode` inteiro positivo, o build falha com um erro como este:

```plaintext noHighlight
Flutter cannot give the split APKs of variant 'release' a versionCode: its
android {} block sets no versionCode, and
<flutter-project>/android/app/src/main/AndroidManifest.xml does not set
android:versionCode. Android reads an APK without a versionCode as versionCode
0. Google Play rejects such APKs, and they cannot be installed over a build of
the app that has a versionCode. Set versionCode = flutter.versionCode in
defaultConfig (or on each product flavor).
```

A correção mais simples é definir `versionCode = flutter.versionCode` no
`defaultConfig` (ou em cada product flavor) e remover o `android:versionCode`
dos seus manifests:

```kotlin title="<flutter-project>/android/app/build.gradle.kts" diff
  android {
      defaultConfig {
-         // Omitted versionCode, or relied on a ${vc} manifest placeholder.
+         // Set a base versionCode so Flutter offsets each ABI APK.
+         versionCode = flutter.versionCode
          versionName = flutter.versionName
      }
  }
```

Com isso, o Flutter lê o `versionCode` do `android {}` e aplica o
`--build-number` automaticamente.
Se você preferir um código fixo no manifest principal, defina um
`android:versionCode` decimal positivo em `src/main/AndroidManifest.xml`
(lembre que o `--build-number` atualiza apenas o `flutter.versionCode`).

Verifique a correção gerando APKs divididos e conferindo um deles com o
`apkanalyzer`:

```bash
flutter build apk --split-per-abi --build-number 42
apkanalyzer manifest version-code build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

Cada ABI informa seu próprio código positivo: 1042 para `armeabi-v7a`, 2042 para
`arm64-v8a` e 4042 para `x86_64`.
Se você distribui fora do Google Play e quer que todos os APKs divididos
compartilhem um único `versionCode`, consulte
[Manter um único código de versão entre APKs divididos][vc-single].

<details>
<summary><strong>Detalhes técnicos: causas do erro, comportamento de versões antigas, limites de estouro e dependências circulares</strong></summary>

Quando o Gradle não encontra `versionCode`, o Flutter segue o AGP e lê
`android:versionCode` apenas do manifest principal
(`src/main/AndroidManifest.xml`), ignorando manifests de build type, flavor,
variante e manifests gerados.
A task `resolveManifestVersionCode<Variant>` rejeita valores ausentes, zero ou
negativos, além de placeholders `${vc}`, recursos `@integer/...` e literais
hexadecimais `0x`.
Essa verificação roda tanto para `--split-per-abi` quanto para
`-Psplit-per-abi=true`, mesmo quando `-P force-version-code-ignoring-abi=true`
está definido.

A menos que `-P force-version-code-ignoring-abi=true` esteja definido, os builds
também falham se `abiOffset * 1000 + versionCode` estourar um inteiro com sinal
de 32 bits (2.147.483.647).
Considerando as três ABIs, o `versionCode` base máximo fica em 2.147.479.647.

Isso é diferente das versões anteriores.
Na 3.50.0 ([Issue 196559][Issue 196559]), omitir `versionCode` no `android {}`
fazia os offsets por ABI serem ignorados e, quando o manifest também não o
definia, os códigos vazios causavam `INSTALL_FAILED_VERSION_DOWNGRADE`.
Na 3.47 e anteriores, `versionCodeOverride` aplicava offset ao
`variant.versionCode` legado: valores ausentes usavam -1 como padrão (resultando
em 999, 1999 e 3999), 0 resultava em 1000, 2000 e 4000, e valores não decimais
lançavam `NumberFormatException`.

Por fim, se uma task registrada por
`variant.sources.manifests.addGeneratedManifestFile` lê `output.versionCode`,
os builds de split que usam só o manifest falham com um erro de
`Circular dependency` que menciona `resolveManifestVersionCode<Variant>` (mesmo
com `-P force-version-code-ignoring-abi=true`).
Definir `versionCode = flutter.versionCode` no `defaultConfig` evita registrar
essa task.

</details>

#### Manter um único código de versão entre APKs divididos {:#keep-a-single-version-code-across-split-apks}

:::caution Google Play e códigos de versão ausentes
Use `force-version-code-ignoring-abi=true` apenas ao distribuir fora do Google
Play, que rejeita APKs divididos da mesma release que compartilham um
`versionCode`.
Essa propriedade não ignora a verificação do manifest descrita em
[Corrigir erros de código de versão do split-per-ABI][vc-split].
:::

Para ignorar os offsets por ABI entre APKs divididos, passe
`-P force-version-code-ignoring-abi=true` na linha de comando:

```bash
flutter build apk --split-per-abi -P force-version-code-ignoring-abi=true
```

Ou defina a propriedade de forma persistente em `android/gradle.properties`:

```properties title="<flutter-project>/android/gradle.properties"
# Keep a single versionCode across --split-per-abi outputs.
force-version-code-ignoring-abi=true
```

## Customizações de build incomuns de apps {:#uncommon-app-build-customizations}

A maioria dos apps não precisa de nada desta seção.
Pule-a, a menos que seus scripts Gradle renomeiem APKs, configurem as tasks
Gradle do Flutter, customizem builds de add-to-app ou AAR, ou ativem o novo DSL
do AGP antecipadamente.

### Renomear, copiar ou transformar saídas de APK {:#rename-copy-or-transform-apk-outputs}

Como o Flutter 3.50 mantém `android.newDsl=false` por padrão, scripts
`applicationVariants` existentes que apenas definem `outputFileName` continuam
funcionando até você ativar `android.newDsl=true` ou atualizar para o AGP 10.
A Variant API do AGP não expõe `outputFileName`. Por isso, ao migrar para longe
de `applicationVariants` (ou se seu script também lê `variant.versionCode`),
registre uma task `Copy` que lê `SingleArtifact.APK` (ou
`SingleArtifact.APK.INSTANCE` no Groovy).
Se seu script também lê `variant.versionCode` ou `output.versionCode`, consulte
[Customizar códigos de versão em scripts de build Gradle][vc-custom].

Uma configuração legada típica de `outputFileName` em `applicationVariants`
tem este formato:

```groovy title="<flutter-project>/android/app/build.gradle"
android {
    applicationVariants.all { variant ->
        variant.outputs.all { output ->
            outputFileName = outputFileName.replace("app-", "myapp-${variant.versionName}-")
        }
    }
}
```

Substitua-a por uma task `Copy` ligada a `SingleArtifact.APK`.
Coloque o import no topo de `android/app/build.gradle.kts` e adicione
`androidComponents {}` ao lado de `android {}`:

```kotlin title="<flutter-project>/android/app/build.gradle.kts"
import com.android.build.api.artifact.SingleArtifact

androidComponents {
    onVariants(selector().all()) { variant ->
        val variantName = variant.name.replaceFirstChar { it.uppercase() }
        val copyApks = tasks.register<Copy>("copy${variantName}RenamedApks") {
            // Read the built APK directory from AGP's Variant API.
            from(variant.artifacts.get(SingleArtifact.APK))
            include("*.apk")
            into(layout.buildDirectory.dir("renamed-apk/${variant.name}"))
            rename { it.replace("app-", "myapp-${flutter.versionName}-") }
        }
        // Run the copy task whenever this variant is assembled.
        tasks.matching { it.name == "assemble$variantName" }.configureEach {
            dependsOn(copyApks)
        }
    }
}
```

O Flutter continua gravando os APKs padrão (`app-release.apk`,
`app-arm64-v8a-release.apk`) em `build/app/outputs/flutter-apk/`, então os
fluxos `flutter build apk` existentes seguem funcionando sem mudanças.

Se uma task customizada transforma `SingleArtifact.APK` no próprio lugar,
preserve o `output-metadata.json` e gere um APK por saída de variante, com o
filtro de ABI correspondente.
Caso contrário, o Gradle falha com um erro que menciona `SingleArtifact.APK`.

### Configurar tasks Gradle do Flutter em scripts de build {:#configure-flutter-gradle-tasks-in-build-scripts}

O Flutter registra `copyFlutterAssets<Variant>` de forma lazy dentro de
`androidComponents.onVariants`, que roda depois que o script de build principal
é avaliado, e apenas para a variante `assemble<Variant>` solicitada.
Por isso, chamar `tasks.named` lança `UnknownTaskException` (mesmo dentro de
`onVariants`).
Essas tasks também usam `CopyFlutterAssetsTask` em vez de
`org.gradle.api.tasks.Copy`, então convertê-las para `Copy` lança
`ClassCastException`.

Encontre as tasks do Flutter de forma lazy com `tasks.matching` e remova
qualquer cast para `Copy`:

```kotlin title="<flutter-project>/android/app/build.gradle.kts" diff
- tasks.named("copyFlutterAssetsDebug", Copy::class) {
+ // Match lazily without casting CopyFlutterAssetsTask to Copy.
+ tasks.matching { it.name == "copyFlutterAssetsDebug" }.configureEach {
      // Custom task configuration.
  }
```

#### Ler assets mesclados a partir de artefatos da Variant API {:#read-merged-assets-from-variant-api-artifacts}

A partir do Flutter 3.50.1, o `CopyFlutterAssetsTask` transforma
`SingleArtifact.ASSETS` depois que o AGP mescla os assets Android
([Issue 196444][Issue 196444]).
Isso significa que `merge<Variant>Assets/` em `build/app/intermediates/` não
contém mais `flutter_assets/`.
Em vez disso, leia `SingleArtifact.ASSETS` (ou `SingleArtifact.ASSETS.INSTANCE`
no Groovy) ou inspecione o APK ou AAB gerado diretamente.

Scripts legados costumam apontar diretamente para o diretório intermediário de
mesclagem:

```kotlin title="<flutter-project>/android/app/build.gradle.kts"
tasks.register("inspectDebugAssets") {
    inputs.dir(layout.buildDirectory.dir("intermediates/assets/debug/mergeDebugAssets"))
}
```

Substitua isso por uma task registrada dentro de `onVariants` que lê
`SingleArtifact.ASSETS`:

```kotlin title="<flutter-project>/android/app/build.gradle.kts"
import com.android.build.api.artifact.SingleArtifact

androidComponents {
    onVariants(selector().withName("debug")) { variant ->
        tasks.register("inspectDebugAssets") {
            // Includes both merged Android assets and flutter_assets/.
            inputs.dir(variant.artifacts.get(SingleArtifact.ASSETS))
        }
    }
}
```

### Atualizar projetos add-to-app e builds de AAR {:#update-add-to-app-projects-and-aar-builds}

#### Remover a propriedade hostAppProjectName {:#remove-the-hostappprojectname-property}

Como o `:flutter` agora anexa assets e bibliotecas JNI em `onVariants`, apps
host com qualquer nome funcionam sem configuração entre projetos.
Manter `flutter.hostAppProjectName` não quebra o build, mas gera um aviso.
Remova-a do `gradle.properties` do seu app host (e do
`.android/gradle.properties` do módulo, se existir):

```properties title="<host-app>/gradle.properties" diff
  org.gradle.jvmargs=-Xmx4G
- flutter.hostAppProjectName=my_host_app
```

#### Definir matchingFallbacks em build types customizados do host {:#set-matchingfallbacks-on-custom-host-build-types}

Se seu app host define build types customizados (como `staging`), defina
`matchingFallbacks` para que o AGP e o Flutter resolvam para o mesmo modo, com
`debug`, `profile` ou `release` listado primeiro:

```kotlin title="<host-app>/app/build.gradle.kts" diff
  android {
      buildTypes {
          create("staging") {
              initWith(getByName("debug"))
+             // Put the target build mode ("debug", "profile", or "release") first.
+             matchingFallbacks += listOf("debug", "release")
          }
      }
  }
```

#### Corresponder product flavors em builds de AAR {:#match-product-flavors-in-aar-builds}

Ao rodar `flutter build aar --flavor <name>`, defina esse flavor no módulo
Flutter e em todos os plugins Android dos quais ele depende.
Variantes de plugin ausentes fazem o build falhar, mas as chamadas customizadas
de `android.publishing.singleVariant` continuam funcionando como antes.

### Ativar o novo DSL do AGP antecipadamente {:#opt-in-to-the-new-agp-dsl-early}

Antes de ativar `android.newDsl=true`, confirme duas coisas:

1. Seu app e seus plugins usam `androidComponents.onVariants` em vez de APIs de
   variantes legadas.
2. Seu app e todos os plugins Android migraram do `kotlin-android` para o
   [Kotlin integrado][Migrating Flutter Android projects to built-in Kotlin]
   (`android.builtInKotlin=true`).
   Como o `kotlin-android` rejeita `android.newDsl=true`, mantenha
   `android.newDsl` e `android.builtInKotlin` como `false` se algum plugin ainda
   aplicar o `kotlin-android`.

Quando as duas condições forem atendidas, ative o novo DSL em
`android/gradle.properties` (o migrador do Flutter preserva uma configuração
existente de `android.newDsl`):

```properties title="<flutter-project>/android/gradle.properties"
# Opt in to the new AGP DSL after migrating off legacy variant APIs and KGP.
android.newDsl=true
android.builtInKotlin=true
```

## Migrar plugins Android {:#migrate-android-plugins}

Se você mantém um plugin Flutter para Android, atualize o script de build Gradle
dele para a Variant API pública do AGP:

- Substitua `android.libraryVariants` e `android.applicationVariants` por
  `androidComponents.onVariants`.
- Evite buscar as tasks do Flutter no nível superior ou converter
  `copyFlutterAssets<Variant>` para `Copy` (consulte
  [Configurar tasks Gradle do Flutter em scripts de build][flutter-tasks]).
- Teste seu app de exemplo no AGP 9.1.1 ou posterior, com `android.newDsl=true`
  e `android.builtInKotlin=true` em `gradle.properties`.

Scripts de build de plugins legados normalmente percorrem `libraryVariants`:

```groovy title="<flutter-plugin>/android/build.gradle"
android.libraryVariants.all { variant ->
    // Custom per-variant plugin configuration.
}
```

Substitua esse callback por `androidComponents.onVariants` para configurar as
variantes de biblioteca pela API pública do AGP:

```kotlin title="<flutter-plugin>/android/build.gradle.kts"
androidComponents {
    // Configure library variants through AGP's public Variant API.
    onVariants(selector().all()) { variant ->
        // Custom per-variant plugin configuration.
    }
}
```

## Cronograma {:#timeline}

Na versão estável: 3.50

## Referências {:#references}

- [Estenda o Android Gradle Plugin][Variant API]: documentação do Android para
  configurar builds e artefatos com `androidComponents.onVariants`.
- [Migrar projetos Flutter Android para o Kotlin integrado][Migrating Flutter Android projects to built-in Kotlin]:
  guia para migrar para longe do Kotlin Gradle Plugin antes de ativar
  `android.newDsl=true`.
- [Issue 180137][Issue 180137]: issue de acompanhamento para ativar
  `android.newDsl=true` por padrão nos templates do Flutter.
- [Issue 190845][Issue 190845]: issue de acompanhamento para migrar plugins
  Android para longe da API de variantes legada.

[add-to-app]: #update-add-to-app-projects-and-aar-builds
[AGP migration timeline]: {{site.android-dev}}/build/releases/gradle-plugin-roadmap#agp-10
[apk-outputs]: #rename-copy-or-transform-apk-outputs
[flutter-tasks]: #configure-flutter-gradle-tasks-in-build-scripts
[Issue 180137]: {{site.repo.flutter}}/issues/180137
[Issue 190845]: {{site.repo.flutter}}/issues/190845
[Issue 196412]: {{site.repo.flutter}}/issues/196412
[Issue 196444]: {{site.repo.flutter}}/issues/196444
[Issue 196559]: {{site.repo.flutter}}/issues/196559
[Issue 196696]: {{site.repo.flutter}}/issues/196696
[Migrating Flutter Android projects to built-in Kotlin]: /release/breaking-changes/migrate-to-built-in-kotlin
[min-versions]: /release/breaking-changes/android-build-tool-minimum-versions
[new AGP DSL]: {{site.android-dev}}/build/releases/agp-9-0-0-release-notes#android-gradle-plugin-new-dsl
[opt-in]: #opt-in-to-the-new-agp-dsl-early
[plugins]: #migrate-android-plugins
[Variant API]: {{site.android-dev}}/build/extend-agp
[vc-custom]: #customize-version-codes-in-gradle-build-scripts
[vc-single]: #keep-a-single-version-code-across-split-apks
[vc-split]: #fix-split-per-abi-version-code-errors
