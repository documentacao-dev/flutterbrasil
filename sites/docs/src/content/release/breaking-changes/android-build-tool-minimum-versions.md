---
ia-translate: true
title: Aumento das versões mínimas das ferramentas de build do Android
description: >-
  O Flutter 3.50 exige o Android Gradle Plugin 9.1.1, o Gradle 9.3.1 e o
  Kotlin Gradle Plugin 2.4.10 (quando aplicado) ou posteriores para compilar
  para Android. O Android Gradle Plugin 10 não é suportado.
---

{% render "docs/breaking-changes.md" %}

## Resumo {:#summary}

O Flutter 3.50 aumenta as versões mínimas das ferramentas de build do Android
em relação ao Flutter 3.47.
Builds configurados abaixo desses mínimos, ou com Android Gradle Plugin (AGP) 10
ou posterior, falham na validação de dependências.

A tabela a seguir compara as versões mínimas, as versões que geram aviso e as
versões padrão dos templates entre o Flutter 3.47 e o Flutter 3.50:

| Dependência | Mínimo no Flutter 3.47 | Mínimo no Flutter 3.50 | Avisa abaixo de (3.50) | Padrão do template (3.50) |
| :--- | :--- | :--- | :--- | :--- |
| Android Gradle Plugin (AGP) | 8.11.1 | **9.1.1** | 9.3.1 | 9.3.1 |
| Gradle | 8.14.0 | **9.3.1** | 9.5.0 | 9.5.0 |
| Kotlin Gradle Plugin (KGP, quando aplicado) | 2.2.20 | **2.4.10** | 2.4.20 | 2.4.20 |
| Java (JDK) | 17 | 17 | 17 | — |

Duas regras de versão se aplicam além dos mínimos da tabela:

- **Validação do KGP:** o Flutter pula a verificação do KGP quando o
  [Kotlin integrado][built-in Kotlin] (`android.builtInKotlin=true`) está ativo.
  Com `android.builtInKotlin=false`, o Flutter Gradle Plugin (FGP) depende do
  KGP `2.4.10`.
  O FGP aplica `kotlin-android` sempre que o KGP está no classpath, mesmo sem
  arquivos de código Kotlin.
  A resolução de dependências do Gradle atualiza versões menores do KGP
  declaradas no bloco `plugins {}` de `settings.gradle(.kts)` (como `2.4.0`)
  para `2.4.10`, e o Flutter registra um aviso.
  Só uma restrição estrita de versão do KGP abaixo de `2.4.10` falha na
  validação.
  Para detalhes, consulte [Kotlin integrado e o novo DSL do AGP][kotlin-and-dsl].
- **Limite superior do AGP 10:** o Flutter 3.50 não oferece suporte ao AGP 10
  ou posterior, e builds configurados com AGP 10 falham na validação.

:::important Projetos do Flutter 3.44 ou 3.47 precisam de atualizações manuais
Nem o `flutter upgrade` nem o `flutter build` atualizam as versões das
ferramentas no diretório `android/` de um app.
Apps sem modificações criados com o Flutter 3.44 ou 3.47 usam versões do AGP
abaixo de `9.1.1` e falham na validação até que sejam atualizados.
:::

[Verifique suas versões][check-versions] para descobrir o que o seu projeto
precisa:

- **Projetos que atendem aos mínimos:** nenhuma mudança é necessária se o seu
  projeto Android já usa AGP de `9.1.1` até `9.x`, Gradle `9.3.1` ou posterior,
  Java 17 ou posterior, e [Kotlin integrado][built-in Kotlin] (ou KGP `2.4.10`
  ou posterior).
  Atualizar para AGP `9.3.1`, Gradle `9.5.0` e Kotlin integrado (ou KGP
  `2.4.20`) é opcional e elimina os avisos de build.
- **Projetos abaixo dos mínimos:** no seu app Flutter ou no projeto host do
  add-to-app (incluindo apps sem modificações criados com o Flutter 3.47 ou
  anterior), atualize o [AGP][update-agp], o [Gradle][update-gradle] e (quando
  `android.builtInKotlin=false`) o [KGP][update-kgp].
  Módulos Flutter independentes regeneram o `.android/` automaticamente quando
  você executa `flutter pub get`.
- **Plugins Android:** os apps que consomem o plugin definem as versões das
  ferramentas.
  Para validar o app `example/` do seu plugin, consulte
  [Teste plugins Flutter][test-plugins].

## Contexto {:#background}

O Flutter verifica as versões do Gradle, do Java, do AGP e do KGP em todo build
Android e aplica uma [política de suporte][support policy] para essas
ferramentas.
O Flutter 3.50 aumenta as versões mínimas por dois motivos:

- Exigir o AGP 9 fornece as APIs públicas do AGP 9 em todo build, então o FGP
  não precisa manter caminhos de código separados para AGP 8 e AGP 9.
- O AGP `9.1.1` e posteriores oferecem suporte ao `compileSdk` 37 (Android 17),
  preparando o Flutter para mirar no Android 17 sem precisar aumentar o mínimo
  de novo.

O [cronograma de migração do AGP][AGP migration timeline] prevê a remoção do DSL
legado, das APIs legadas de variantes e da opção de saída
`android.newDsl=false` no AGP 10.
Como o Flutter ainda não validou o AGP 10, o Flutter 3.50 rejeita o AGP 10 ou
posterior na validação de dependências:

```plaintext noHighlight
Error: Your project's Android Gradle Plugin version (10.0.0) is not yet
supported. Flutter does not support Android Gradle Plugin 10, and support
will be added in a future Flutter release. Please downgrade your
Android Gradle Plugin version to a version below 10.0.0 to continue.
Alternatively, use the flag "--android-skip-build-dependency-validation"
to bypass this check (unsupported; your build may fail).
```

Quando a versão de uma dependência fica abaixo do mínimo, o build falha com um
erro de validação que informa a versão necessária:

```plaintext noHighlight
Error: Your project's Android Gradle Plugin version (Android Gradle Plugin
version 9.1.0) is lower than Flutter's minimum supported version of
Android Gradle Plugin version 9.1.1. Please upgrade your Android Gradle
Plugin version.
Alternatively, use the flag "--android-skip-build-dependency-validation"
to bypass this check.
```

## Guia de migração {:#migration-guide}

### Verifique suas versões {:#check-your-versions}

Inspecione os arquivos de build e as configurações de toolchain do seu app
Flutter (ou do projeto Android host, nos builds add-to-app):

- **AGP e KGP:** verifique o `plugins {}` em `android/settings.gradle.kts`
  (ou `android/settings.gradle`), ou verifique `gradle/libs.versions.toml`.
  Consulte [Atualize o Android Gradle Plugin][update-agp] e
  [Atualize o Kotlin Gradle Plugin][update-kgp].
- **Gradle:** verifique a propriedade `distributionUrl` em
  `android/gradle/wrapper/gradle-wrapper.properties`.
  Consulte [Atualize o Gradle][update-gradle].
- **Java (JDK):** execute `flutter doctor -v` e verifique a linha
  `Java version` em **Android toolchain**.

Em um módulo Flutter independente, executar `flutter pub get` regenera o
diretório efêmero `.android/` com os padrões do Flutter 3.50.

### Atualize o Android Gradle Plugin {:#update-the-android-gradle-plugin}

Antes de atualizar o AGP, verifique dois requisitos de compatibilidade:

- O AGP `9.3.1` exige o Gradle `9.5.0` ou posterior (consulte
  [Atualize o Gradle][update-gradle]).
  O AGP `9.1.1` funciona com o Gradle `9.3.1` ou posterior.
- Se você estiver atualizando do AGP 8, revise também
  [Kotlin integrado e o novo DSL do AGP][kotlin-and-dsl].

Atualize o AGP para `9.3.1` (o padrão do template do Flutter 3.50) para
eliminar os avisos, ou para pelo menos `9.1.1`.
Defina a versão de `com.android.application` no bloco `plugins {}` de
`android/settings.gradle.kts` (ou `android/settings.gradle`).

Código antes da migração:

```kotlin title="<flutter-project>/android/settings.gradle.kts"
plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.1.0" apply false
    // ...
}
```

Código depois da migração:

```kotlin title="<flutter-project>/android/settings.gradle.kts"
plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // Minimum in 3.50 is 9.1.1; 9.3.1 clears warnings (requires Gradle 9.5.0+).
    id("com.android.application") version "9.3.1" apply false
    // ...
}
```

### Atualize o Gradle {:#update-gradle}

Antes de atualizar o wrapper do Gradle, verifique as versões do Java e do AGP:

- O Gradle 9 exige Java 17 ou posterior.
  Se o Flutter usar um JDK mais antigo, execute
  `flutter config --jdk-dir=JDK_DIR`, substituindo `JDK_DIR` pelo caminho do
  seu Java 17 ou posterior.
- Cada versão do AGP exige uma versão mínima do Gradle.
  O AGP `9.1` exige pelo menos o Gradle `9.3.1`, e o AGP `9.3` exige pelo menos
  o Gradle `9.5.0`.
  Para outras combinações, consulte a
  [tabela de compatibilidade entre AGP e Gradle][AGP and Gradle compatibility table].

Defina `distributionUrl` em `android/gradle/wrapper/gradle-wrapper.properties`
para o Gradle `9.5.0` (ou `9.3.1` com o AGP `9.1.1`).

Código antes da migração:

```properties title="<flutter-project>/android/gradle/wrapper/gradle-wrapper.properties"
distributionUrl=https\://services.gradle.org/distributions/gradle-9.1.0-all.zip
```

Código depois da migração:

```properties title="<flutter-project>/android/gradle/wrapper/gradle-wrapper.properties"
# Minimum in 3.50 is 9.3.1; AGP 9.3.1 requires Gradle 9.5.0 or later.
distributionUrl=https\://services.gradle.org/distributions/gradle-9.5.0-all.zip
```

### Atualize o Kotlin Gradle Plugin {:#update-the-kotlin-gradle-plugin}

Pule esta etapa se o seu projeto usar [Kotlin integrado][built-in Kotlin]
(`android.builtInKotlin=true`).
Com `android.builtInKotlin=false`, atualize o KGP para `2.4.20` para eliminar
os avisos, ou para pelo menos `2.4.10`.
Defina a versão de `org.jetbrains.kotlin.android` no bloco `plugins {}` de
`android/settings.gradle.kts` (ou `android/settings.gradle`).

Código antes da migração:

```kotlin title="<flutter-project>/android/settings.gradle.kts"
plugins {
    // ...
    id("org.jetbrains.kotlin.android") version "2.4.0" apply false
}
```

Código depois da migração:

```kotlin title="<flutter-project>/android/settings.gradle.kts"
plugins {
    // ...
    // Minimum when applied is 2.4.10; 2.4.20 clears warnings.
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}
```

Aplicar o KGP está obsoleto no AGP 9, e o Flutter registra um aviso quando o
seu app ou um plugin o aplica ([Issue 184837][Issue 184837]).
Para migrar para longe do KGP em vez de atualizar a versão, siga o
[guia de Kotlin integrado para desenvolvedores de apps][built-in Kotlin guide for app developers].

### Teste plugins Flutter {:#test-flutter-plugins}

Plugins Flutter compilam com as versões de AGP, Gradle e KGP configuradas pelo
app que os consome.
Teste o app `example/` do seu plugin com o AGP `9.3.1` e o Gradle `9.5.0`, os
padrões do template do Flutter 3.50.
Se o seu app de exemplo não puder usar essas versões, teste com pelo menos o
AGP `9.1.1` e o Gradle `9.3.1`, os mínimos do Flutter 3.50.

Depois, teste os dois valores de `android.builtInKotlin` em
`example/android/gradle.properties`:

- `android.builtInKotlin=false` confirma que o app de exemplo compila sem
  alterações.
- `android.builtInKotlin=true` confirma que o plugin está pronto para o Kotlin
  integrado.
  Se o build falhar, migre o seu plugin seguindo o
  [guia de Kotlin integrado para autores de plugins][built-in Kotlin guide for plugin authors].

## Kotlin integrado e o novo DSL do AGP {:#built-in-kotlin-and-the-new-agp-dsl}

O AGP 9 ativa o [Kotlin integrado][built-in Kotlin] por padrão (rejeitando o
plugin `kotlin-android`) e expõe apenas o [novo DSL do AGP][new AGP DSL].
O Flutter mantém scripts de build e plugins existentes compatíveis com esses
padrões por meio de duas propriedades do Gradle em `android/gradle.properties`:

- `flutter create` grava `android.builtInKotlin=false` e `android.newDsl=false`
  em novos projetos.
- Se alguma das propriedades estiver ausente, a ferramenta do Flutter a adiciona
  na próxima vez que você executar `flutter run` ou `flutter build`.
  Isso inclui executar o projeto Flutter a partir de uma IDE como Android Studio
  ou VS Code com o plugin do Flutter, que chama `flutter run`.
- Compilar diretamente com o Gradle não adiciona as propriedades.
  Isso inclui `./gradlew`, abrir o diretório `android/` como projeto do Android
  Studio, `flutter build aar` e builds do app host do add-to-app.

Se você estiver compilando diretamente com o Gradle, confirme que
`<flutter-project>/android/gradle.properties` define as duas propriedades:

```properties title="<flutter-project>/android/gradle.properties"
# Keep legacy KGP and DSL compatibility until your app and plugins migrate.
android.builtInKotlin=false
android.newDsl=false
```

:::note
Para add-to-app, defina as mesmas propriedades em
`<host-app-project>/gradle.properties`.
:::

Use os guias a seguir quando estiver pronto para adotar os padrões do AGP 9:

- Para se preparar para `android.builtInKotlin=true`, migre para o Kotlin
  integrado seguindo
  [Migrando projetos Android do Flutter para o Kotlin integrado][built-in Kotlin],
  que reúne os guias de migração
  [para desenvolvedores de apps][built-in Kotlin guide for app developers] e
  [para autores de plugins][built-in Kotlin guide for plugin authors].
  Essa migração se aplica apenas a apps e plugins que aplicam KGP
  (`kotlin-android` ou `org.jetbrains.kotlin.android`) em `build.gradle` ou
  `build.gradle.kts`.
  Se o seu projeto não aplica KGP, não migre para o Kotlin integrado.
- Para preparar scripts de build personalizados para `android.newDsl=true`,
  consulte [Estenda o Android Gradle Plugin][Variant API].
  O Flutter 3.50 usa `android.newDsl=false` por padrão, mantendo os tipos
  legados do `android {}` do AGP disponíveis até que você ative
  `android.newDsl=true` ([Issue 180137][Issue 180137]).

## Cronograma {:#timeline}

Na versão estável: 3.50

## Referências {:#references}

- [Política de suporte às versões de dependências do Android][support policy]:
  política que define as versões mínimas, as que geram aviso e as padrão de
  template para as ferramentas de build Android no Flutter.
- [Tabela de compatibilidade entre AGP e Gradle][AGP and Gradle compatibility table]:
  matriz oficial do Android para combinar versões de AGP, Gradle e JDK.
- [Cronograma de migração de DSL e API do AGP][AGP migration timeline]:
  cronograma oficial do Android para a remoção do DSL legado e das APIs de
  variantes.
- [Migrando projetos Android do Flutter para o Kotlin integrado][built-in Kotlin]:
  guia para remover o plugin `kotlin-android`, obsoleto no AGP 9 e posteriores.
- [Issue 180137][Issue 180137]: issue de acompanhamento para ativar
  `android.newDsl=true` por padrão nos templates de projeto do Flutter.
- [Issue 184837][Issue 184837]: issue de acompanhamento para remover o suporte
  legado ao Kotlin Gradle Plugin em uma versão futura do Flutter.

[AGP and Gradle compatibility table]: {{site.android-dev}}/build/releases/about-agp#updating-gradle
[AGP migration timeline]: {{site.android-dev}}/build/releases/gradle-plugin-roadmap#agp-10
[built-in Kotlin]: /release/breaking-changes/migrate-to-built-in-kotlin
[built-in Kotlin guide for app developers]: /release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers
[built-in Kotlin guide for plugin authors]: /release/breaking-changes/migrate-to-built-in-kotlin/for-plugin-authors
[check-versions]: #check-your-versions
[Issue 180137]: {{site.repo.flutter}}/issues/180137
[Issue 184837]: {{site.repo.flutter}}/issues/184837
[kotlin-and-dsl]: #built-in-kotlin-and-the-new-agp-dsl
[new AGP DSL]: {{site.android-dev}}/build/releases/agp-9-0-0-release-notes#android-gradle-plugin-new-dsl
[support policy]: /go/android-dependency-versions
[test-plugins]: #test-flutter-plugins
[update-agp]: #update-the-android-gradle-plugin
[update-gradle]: #update-gradle
[update-kgp]: #update-the-kotlin-gradle-plugin
[Variant API]: {{site.android-dev}}/build/extend-agp
