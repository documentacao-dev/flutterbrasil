---
ia-translate: true
title: Componentes diferidos do Android exigem Play Feature Delivery
description: >-
  O embedding Android do Flutter agora usa o Play Feature Delivery
  em vez da biblioteca Play Core para componentes diferidos.
---

{% render "docs/breaking-changes.md" %}

## Resumo {:#summary}

Apps Android que usam componentes diferidos devem depender de
`com.google.android.play:feature-delivery` em vez de
`com.google.android.play:core`.
Apps que ainda dependem do Play Core podem falhar no build em modo release
com erros `Missing class com.google.android.gms.tasks.Task` do R8,
ou travar com um `java.lang.NoSuchMethodError`
ao carregar um componente diferido.

## Contexto {:#background}

A implementação padrão de componentes diferidos do Flutter,
`PlayStoreDeferredComponentManager`, usa as APIs de instalação dividida
(split install) do Google Play para baixar os componentes diferidos.
O embedding Android do Flutter era compilado com a biblioteca monolítica Play Core
(`com.google.android.play:core`), e o [guia de componentes diferidos][deferred components guide]
orientava os apps a adicioná-la.

O Play Core 1.x é incompatível com apps que têm como alvo o
Android 14 (API 34) ou posterior, e o Google Play Console sinaliza os apps que
a incluem.
O Google dividiu o Play Core em bibliotecas independentes,
como o Play Feature Delivery.
O Play Feature Delivery retorna
`com.google.android.gms.tasks.Task` em suas APIs
em vez de `com.google.android.play.core.tasks.Task`,
então os apps não conseguiam trocar de biblioteca sem que o embedding
travasse ([Issue 195160][Issue 195160]).

O embedding Android do Flutter agora é compilado com o
Play Feature Delivery 2.1.0.
O embedding não declara o Play Feature Delivery como dependência,
então os apps que usam componentes diferidos devem adicioná-lo por conta própria.

Em builds release de apps que ainda não migraram,
o R8 pode falhar com erros como os seguintes:

```plaintext
Missing class com.google.android.gms.tasks.Task (referenced from: void io.flutter.embedding.engine.deferredcomponents.PlayStoreDeferredComponentManager.installDeferredComponent(int, java.lang.String))
```

Se o build funcionar, por exemplo porque outra dependência
inclui as classes `com.google.android.gms.tasks`,
o app trava quando chama `loadLibrary()` em um import diferido,
com um erro como o seguinte:

```plaintext
java.lang.NoSuchMethodError: No interface method startInstall(Lcom/google/android/play/core/splitinstall/SplitInstallRequest;)Lcom/google/android/gms/tasks/Task; in class Lcom/google/android/play/core/splitinstall/SplitInstallManager;
```

Como o `loadLibrary()` chega ao embedding por meio de código nativo,
os relatórios de falha podem mostrar isso como uma falha nativa (`SIGABRT`),
com o erro Java registrado logo antes.

## Guia de migração {:#migration-guide}

No arquivo `build.gradle.kts` ou `build.gradle` no nível do app,
substitua a dependência do Play Core pelo Play Feature Delivery.

Código antes da migração:

<Tabs key="android-build-language">
<Tab name="Kotlin">

```kotlin title="android/app/build.gradle.kts"
dependencies {
    implementation("com.google.android.play:core:1.8.0")
}
```

</Tab>
<Tab name="Groovy">

```groovy title="android/app/build.gradle"
dependencies {
    implementation "com.google.android.play:core:1.8.0"
}
```

</Tab>
</Tabs>

Código após a migração:

<Tabs key="android-build-language">
<Tab name="Kotlin">

```kotlin title="android/app/build.gradle.kts"
dependencies {
    implementation("com.google.android.play:feature-delivery:2.1.0")
}
```

</Tab>
<Tab name="Groovy">

```groovy title="android/app/build.gradle"
dependencies {
    implementation "com.google.android.play:feature-delivery:2.1.0"
}
```

</Tab>
</Tabs>

O mesmo vale para qualquer outra versão do Play Core, como a `1.10.3`.
Remova o Play Core em vez de manter as duas bibliotecas.
As duas bibliotecas contêm muitas das mesmas classes,
então mantê-las juntas causa erros de build por classes duplicadas.

O Play Core também pode entrar por meio de outras dependências.
Se você usa `com.google.android.play:core-ktx`,
substitua-a por `com.google.android.play:feature-delivery-ktx:2.1.0`.
Se você ainda vir erros de classes duplicadas,
execute `./gradlew :app:dependencies` no diretório `android`
para descobrir qual dependência traz o Play Core,
e migre-a conforme descrito no [guia de migração do Play Core][Play Core migration guide]
do Android.
Se o seu código Android importa `com.google.android.play.core.tasks.*`,
troque esses imports por `com.google.android.gms.tasks.*`.

O Play Feature Delivery mantém os mesmos nomes de pacote do Play Core
para as classes de instalação dividida, como
`com.google.android.play.core.splitcompat.SplitCompatApplication`.
Se o seu app usa `FlutterPlayStoreSplitApplication`,
`SplitCompatApplication` ou `SplitCompat`,
você não precisa alterar o `AndroidManifest.xml` nem o código do app.

Se o R8 reportar classes ausentes de `com.google.android.gms.tasks` ou
`com.google.android.play.core`,
adicione a dependência do Play Feature Delivery
em vez de adicionar regras `-dontwarn`.
As regras `-dontwarn` escondem a dependência ausente
até que o app trave em tempo de execução.
Se o seu app não usa componentes diferidos,
esses erros geralmente vêm de uma regra de keep ampla,
como `-keep class io.flutter.** { *; }`.
Restrinja essa regra.

## Linha do tempo {:#timeline}

Incluído na versão: TBD<br>
Na versão estável: Ainda não

## Referências {:#references}

Issues relevantes:

* [Issue 195160][Issue 195160]

PRs relevantes:

* [Migrate deferred components to Play Feature Delivery][Migrate deferred components to Play Feature Delivery]

[deferred components guide]: /perf/deferred-components
[Issue 195160]: {{site.repo.flutter}}/issues/195160
[Migrate deferred components to Play Feature Delivery]: {{site.repo.flutter}}/pull/197794
[Play Core migration guide]: {{site.android-dev}}/guide/playcore#playcore-migration
