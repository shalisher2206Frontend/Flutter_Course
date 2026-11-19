import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/api/api_exception.dart';
import 'features/users/user.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final api = ApiClient(Client());
  final repository = UserRepository(api);
  const runDemo = bool.fromEnvironment('PRACTICE11_DEMO');
  if (runDemo) {
    await _checkPractice(repository);
  }

  runApp(
    Provider<ApiClient>(
      create: (_) => api,
      lazy: false,
      dispose: (_, client) => client.close(),
      child: ChangeNotifierProvider(
        create: (_) {
          final model = UsersModel(repository);
          unawaited(model.load());
          return model;
        },
        child: const App(),
      ),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Users',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const UsersScreen(),
    );
  }
}

Future<void> _checkPractice(UserRepository repository) async {
  final user = User.fromJson(jsonDecode(_userOne) as Map<String, dynamic>);
  debugPrint(user.toString());

  try {
    final users = await repository.getAll();
    for (final user in users) {
      debugPrint(user.name);
    }

    try {
      await repository.getById(999);
    } on NotFoundException {
      debugPrint('not found');
    }

    final created = await repository.create(user);
    debugPrint('Created user ID: ${created.id}');
  } on ApiException catch (error) {
    debugPrint('Demo request failed: $error');
  }
}

const _userOne = r'''
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": {"lat": "-37.3159", "lng": "81.1496"}
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
''';
