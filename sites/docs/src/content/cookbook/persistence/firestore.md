---
ia-translate: true
title: Persistir dados com Cloud Firestore
description: >-
  Como armazenar, ler, atualizar e excluir documentos no Cloud Firestore
  a partir de um app Flutter, e escutar atualizações em tempo real.
---

<?code-excerpt path-base="cookbook/persistence/firestore/"?>

:::note
Este guia usa o plugin [`cloud_firestore`][`cloud_firestore`],
que tem suporte para Android, iOS e web, com suporte beta para
macOS e Windows (somente desenvolvimento local).
Para o suporte mais atual por plataforma, consulte a
[tabela de plugins do Firebase][Firebase plugin table].
:::

[`cloud_firestore`]: {{site.pub-pkg}}/cloud_firestore
[Firebase plugin table]: {{site.firebase}}/docs/flutter/setup#available-plugins

Se os dados do seu app precisam ficar na nuvem, sincronizar entre
dispositivos e continuar funcionando quando a rede cai,
o [Cloud Firestore][Cloud Firestore] é o padrão recomendado.
O Cloud Firestore é um banco de dados de documentos NoSQL do Firebase que
armazena dados como documentos organizados em coleções,
envia as alterações para os clientes conectados em tempo real
e guarda os dados em cache no dispositivo, para que leituras e escritas
funcionem offline. Para comparar o Cloud Firestore com SQLite no dispositivo,
armazenamento chave-valor e Firebase SQL Connect, consulte
[Escolha um banco de dados para seu app Flutter][Choose a database for your Flutter app].

[Cloud Firestore]: {{site.firebase}}/docs/firestore
[Choose a database for your Flutter app]: /data-and-backend/persistence/choose-a-database

Esta receita demonstra o básico de usar o `cloud_firestore`
para adicionar, ler, atualizar e excluir dados sobre vários cachorros,
e para exibir uma lista que se atualiza automaticamente quando os dados mudam.
Ela usa o mesmo modelo `Dog` da [receita de SQLite][SQLite recipe],
para que você possa comparar as duas abordagens lado a lado.

[SQLite recipe]: /cookbook/persistence/sqlite

Esta receita usa as seguintes etapas:

  1. Adicione as dependências.
  2. Conecte seu app ao Firebase.
  3. Defina o modelo de dados `Dog`.
  4. Adicione um `Dog` à coleção.
  5. Leia a lista de cachorros.
  6. Escute atualizações em tempo real.
  7. Atualize um `Dog` na coleção.
  8. Exclua um `Dog` da coleção.

{% render "docs/cookbook/material-ui-dependency.md", site: site %}

## 1. Adicione as dependências {:#1-add-the-dependencies}

Para trabalhar com o Cloud Firestore, adicione os pacotes `firebase_core` e
`cloud_firestore`.

  * O pacote `firebase_core` conecta seu app a um projeto Firebase.
  * O pacote `cloud_firestore` fornece classes e funções para
    ler e escrever dados do Cloud Firestore.

Para adicionar os pacotes como dependências, execute `flutter pub add`:

```console
$ flutter pub add firebase_core cloud_firestore
```

Não esqueça de importar os pacotes no arquivo em que você vai trabalhar.

<?code-excerpt "lib/main.dart (imports)"?>
```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
```

## 2. Conecte seu app ao Firebase {:#2-connect-your-app-to-firebase}

Diferente de um banco de dados local, o Cloud Firestore precisa de um projeto
Firebase com um banco de dados Firestore para armazenar seus dados.
Se você ainda não configurou o Firebase para o seu app:

1. Crie um banco de dados do Cloud Firestore para o seu projeto no
   [console do Firebase][Firebase console]. Escolha o **test mode** enquanto
   estiver prototipando e, depois, restrinja o acesso antes de publicar.
2. Instale a [Firebase CLI][Firebase CLI], faça login, instale a
   FlutterFire CLI e execute `flutterfire configure` a partir da
   raiz do seu projeto:

   ```console
   $ firebase login
   $ dart pub global activate flutterfire_cli
   $ flutterfire configure
   ```

Isso registra seu app no seu projeto Firebase e gera
`lib/firebase_options.dart`, ao qual o import da etapa anterior se refere.
Em seguida, marque `main()` como `async` e inicialize o Firebase
antes de chamar `runApp()`:

<?code-excerpt "lib/main.dart (initializeApp)"?>
```dart
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

Para um passo a passo completo da configuração do Firebase e do Firestore, consulte
[Conecte um app Flutter ao Firebase][Connect a Flutter app to Firebase] e o
[quickstart do Cloud Firestore][Cloud Firestore quickstart].

[Firebase console]: https://console.firebase.google.com/
[Firebase CLI]: {{site.firebase}}/docs/cli
[Connect a Flutter app to Firebase]: /data-and-backend/firebase#connect-a-flutter-app-to-firebase
[Cloud Firestore quickstart]: {{site.firebase}}/docs/firestore/quickstart

## 3. Defina o modelo de dados Dog {:#3-define-the-dog-data-model}

Antes de gravar dados, defina quais dados precisam ser armazenados.
Neste exemplo, defina uma classe `Dog` que contém três dados:
um `id` único, o `name` e a `age` de cada cachorro.

O Cloud Firestore armazena cada cachorro como um *documento* em uma
*coleção* `dogs`. Um documento é um conjunto de campos nomeados, semelhante a
um `Map`, e todo documento tem um ID do tipo string.
Como o ID faz parte do caminho do documento e não é um campo,
a classe `Dog` converte de e para o Firestore em duas etapas:

  * `toFirestore()` retorna os campos `name` e `age` a serem gravados.
  * `Dog.fromFirestore()` lê esses campos de um snapshot do documento
    e pega o `id` do próprio documento.

<?code-excerpt "lib/main.dart (dog)"?>
```dart
class Dog {
  // Firestore document IDs are strings.
  final String id;
  final String name;
  final int age;

  const Dog({required this.id, required this.name, required this.age});

  // Create a Dog from a Firestore document.
  // The document ID becomes the dog's id.
  factory Dog.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Document ${doc.id} has no data.');
    }
    return Dog(
      id: doc.id,
      name: data['name'] as String,
      age: (data['age'] as num).toInt(),
    );
  }

  // Convert a Dog into a Map. The keys become field names in Firestore.
  // The id isn't included because it's the document ID, not a field.
  Map<String, Object?> toFirestore() {
    return {'name': name, 'age': age};
  }

  @override
  String toString() {
    return 'Dog{id: $id, name: $name, age: $age}';
  }
}
```

:::tip
Para modelos maiores, o `cloud_firestore` pode converter documentos de e para
suas classes automaticamente com `withConverter()`.
Para saber mais, consulte [Objetos customizados][Custom objects] na
documentação do Cloud Firestore.
:::

[Custom objects]: {{site.firebase}}/docs/firestore/query-data/get-data#custom_objects

## 4. Adicione um Dog à coleção {:#4-add-a-dog-to-the-collection}

Obtenha uma referência para a coleção `dogs`.
Você não precisa criar a coleção antes;
o Cloud Firestore a cria na primeira vez que você grava um documento nela.

<?code-excerpt "lib/main.dart (collection)"?>
```dart
// A reference to the `dogs` collection.
// Firestore creates the collection the first time you write to it.
// Access this after `Firebase.initializeApp()` completes.
final CollectionReference<Map<String, dynamic>> dogsRef = FirebaseFirestore
    .instance
    .collection('dogs');
```

Para adicionar um cachorro, chame [`add()`][`add()`] na coleção com os campos
a serem armazenados. O Cloud Firestore gera um ID de documento único para você.

<?code-excerpt "lib/main.dart (addDog)"?>
```dart
// Add a new dog. Firestore generates a unique document ID.
Future<void> addDog(String name, int age) async {
  await dogsRef.add({'name': name, 'age': age});
}
```

Se você precisar escolher o ID, chame `dogsRef.doc(id).set(...)`
no lugar.

[`add()`]: {{site.pub-api}}/cloud_firestore/latest/cloud_firestore/CollectionReference/add.html

## 5. Leia a lista de cachorros {:#5-read-the-list-of-dogs}

Para ler a coleção uma vez, chame [`get()`][`get()`].
Ele retorna um `QuerySnapshot` com um snapshot de documento para cada cachorro,
que você pode converter em objetos `Dog`.

<?code-excerpt "lib/main.dart (getDogs)"?>
```dart
// Read the dogs collection once.
Future<List<Dog>> getDogs() async {
  final snapshot = await dogsRef.get();
  return [for (final doc in snapshot.docs) Dog.fromFirestore(doc)];
}
```

[`get()`]: {{site.pub-api}}/cloud_firestore/latest/cloud_firestore/Query/get.html

## 6. Escute atualizações em tempo real {:#6-listen-for-realtime-updates}

Ler uma vez é útil, mas a principal vantagem do Cloud Firestore sobre um banco
de dados local é que ele pode enviar as alterações para o seu app
conforme elas acontecem, sejam vindas deste dispositivo, de outro dispositivo
ou do seu backend.

Para escutar uma coleção, chame [`snapshots()`][`snapshots()`] em vez de
`get()`. Ele retorna um `Stream` que emite um novo `QuerySnapshot` sempre que
um documento correspondente é adicionado, alterado ou removido.
Você também pode ordenar ou filtrar os resultados com métodos de query,
como `orderBy()` e `where()`, antes de escutar.

<?code-excerpt "lib/main.dart (watchDogs)"?>
```dart
// Listen to the dogs collection.
// The stream emits a new list whenever any dog changes.
Stream<List<Dog>> watchDogs() {
  return dogsRef
      .orderBy('name')
      .snapshots()
      .map(
        (snapshot) => [for (final doc in snapshot.docs) Dog.fromFirestore(doc)],
      );
}
```

Em um widget, passe o stream para um `StreamBuilder` para reconstruir a UI
sempre que novos dados chegarem. Crie o stream uma vez, fora do `build()`,
para que o widget não se inscreva novamente a cada rebuild.

<?code-excerpt "lib/main.dart (ui)"?>
```dart
class DogListScreen extends StatefulWidget {
  const DogListScreen({super.key});

  @override
  State<DogListScreen> createState() => _DogListScreenState();
}

class _DogListScreenState extends State<DogListScreen> {
  // Create the stream once so that it isn't recreated on every rebuild.
  final Stream<List<Dog>> _dogsStream = watchDogs();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dogs')),
      body: StreamBuilder<List<Dog>>(
        stream: _dogsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final dogs = snapshot.data!;
          return ListView.builder(
            itemCount: dogs.length,
            itemBuilder: (context, index) {
              final dog = dogs[index];
              return ListTile(
                title: Text(dog.name),
                subtitle: Text('Age: ${dog.age}'),
                // Tap a dog to make it a year older.
                onTap: () => updateDog(
                  Dog(id: dog.id, name: dog.name, age: dog.age + 1),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => deleteDog(dog.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => addDog('Fido', 35),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

[`snapshots()`]: {{site.pub-api}}/cloud_firestore/latest/cloud_firestore/Query/snapshots.html

## 7. Atualize um Dog na coleção {:#7-update-a-dog-in-the-collection}

Para alterar um cachorro existente, obtenha uma referência ao documento dele com
`doc()` e chame [`update()`][`update()`] com os campos a serem alterados.
Os campos que você não incluir permanecem como estão.
Diferente de `set()`, `update()` falha se o documento não existir.

<?code-excerpt "lib/main.dart (updateDog)"?>
```dart
// Update the fields of an existing dog.
Future<void> updateDog(Dog dog) async {
  await dogsRef.doc(dog.id).update(dog.toFirestore());
}
```

[`update()`]: {{site.pub-api}}/cloud_firestore/latest/cloud_firestore/DocumentReference/update.html

## 8. Exclua um Dog da coleção {:#8-delete-a-dog-from-the-collection}

Para remover um cachorro, obtenha uma referência ao documento dele e chame
[`delete()`][`delete()`].

<?code-excerpt "lib/main.dart (deleteDog)"?>
```dart
// Delete a dog by its document ID.
Future<void> deleteDog(String id) async {
  await dogsRef.doc(id).delete();
}
```

[`delete()`]: {{site.pub-api}}/cloud_firestore/latest/cloud_firestore/DocumentReference/delete.html

## Trabalhe offline {:#work-offline}

No Android e nas plataformas Apple, o Cloud Firestore armazena em cache os
documentos que seu app lê e coloca em fila as escritas feitas enquanto está
offline. O `snapshots()` reflete as escritas locais imediatamente a partir do
cache, e `add()`, `update()` e `delete()` são sincronizados com o servidor
quando a conexão volta. Como o `Future` retornado por uma escrita só termina
quando o servidor confirma, evite bloquear sua UI com `await` nas escritas
quando você espera que os usuários fiquem offline.

A persistência offline vem desativada por padrão na web. Para ativá-la,
configure `Settings(persistenceEnabled: true)` em
`FirebaseFirestore.instance.settings` antes de ler ou escrever dados.
Para saber mais, consulte [Acesse dados offline][Access data offline].

[Access data offline]: {{site.firebase}}/docs/firestore/manage-data/enable-offline

## Proteja seus dados {:#secure-your-data}

:::warning
Se você criou seu banco de dados no **test mode** do console do Firebase,
qualquer pessoa pode lê-lo e escrevê-lo, e as regras expiram após 30 dias.
Antes de publicar, escreva as [Regras de Segurança do Cloud Firestore][Cloud Firestore Security Rules]
que restrinjam o acesso, normalmente exigindo que os usuários façam login com o
[Firebase Authentication][Firebase Authentication].
:::

[Cloud Firestore Security Rules]: {{site.firebase}}/docs/firestore/security/get-started
[Firebase Authentication]: /data-and-backend/firebase#authenticate-users-with-firebase-authentication

## Exemplo completo {:#complete-example}

O app a seguir mostra todas as peças juntas: ele se conecta ao Firebase,
exibe uma lista de cachorros ao vivo e permite adicionar, atualizar e
excluir cada um.

<?code-excerpt "lib/main.dart"?>
```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const DogApp());
}

// A reference to the `dogs` collection.
// Firestore creates the collection the first time you write to it.
// Access this after `Firebase.initializeApp()` completes.
final CollectionReference<Map<String, dynamic>> dogsRef = FirebaseFirestore
    .instance
    .collection('dogs');

// Add a new dog. Firestore generates a unique document ID.
Future<void> addDog(String name, int age) async {
  await dogsRef.add({'name': name, 'age': age});
}

// Read the dogs collection once.
Future<List<Dog>> getDogs() async {
  final snapshot = await dogsRef.get();
  return [for (final doc in snapshot.docs) Dog.fromFirestore(doc)];
}

// Listen to the dogs collection.
// The stream emits a new list whenever any dog changes.
Stream<List<Dog>> watchDogs() {
  return dogsRef
      .orderBy('name')
      .snapshots()
      .map(
        (snapshot) => [for (final doc in snapshot.docs) Dog.fromFirestore(doc)],
      );
}

// Update the fields of an existing dog.
Future<void> updateDog(Dog dog) async {
  await dogsRef.doc(dog.id).update(dog.toFirestore());
}

// Delete a dog by its document ID.
Future<void> deleteDog(String id) async {
  await dogsRef.doc(id).delete();
}

class Dog {
  // Firestore document IDs are strings.
  final String id;
  final String name;
  final int age;

  const Dog({required this.id, required this.name, required this.age});

  // Create a Dog from a Firestore document.
  // The document ID becomes the dog's id.
  factory Dog.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Document ${doc.id} has no data.');
    }
    return Dog(
      id: doc.id,
      name: data['name'] as String,
      age: (data['age'] as num).toInt(),
    );
  }

  // Convert a Dog into a Map. The keys become field names in Firestore.
  // The id isn't included because it's the document ID, not a field.
  Map<String, Object?> toFirestore() {
    return {'name': name, 'age': age};
  }

  @override
  String toString() {
    return 'Dog{id: $id, name: $name, age: $age}';
  }
}

class DogApp extends StatelessWidget {
  const DogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: DogListScreen());
  }
}

class DogListScreen extends StatefulWidget {
  const DogListScreen({super.key});

  @override
  State<DogListScreen> createState() => _DogListScreenState();
}

class _DogListScreenState extends State<DogListScreen> {
  // Create the stream once so that it isn't recreated on every rebuild.
  final Stream<List<Dog>> _dogsStream = watchDogs();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dogs')),
      body: StreamBuilder<List<Dog>>(
        stream: _dogsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final dogs = snapshot.data!;
          return ListView.builder(
            itemCount: dogs.length,
            itemBuilder: (context, index) {
              final dog = dogs[index];
              return ListTile(
                title: Text(dog.name),
                subtitle: Text('Age: ${dog.age}'),
                // Tap a dog to make it a year older.
                onTap: () => updateDog(
                  Dog(id: dog.id, name: dog.name, age: dog.age + 1),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => deleteDog(dog.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => addDog('Fido', 35),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```
