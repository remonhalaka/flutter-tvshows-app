import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/home.dart';
import 'services/auth_model.dart';
import 'services/history_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authModel = AuthModel();
  await authModel.loadFromPreferences();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthModel>.value(value: authModel),
        ChangeNotifierProvider<HistoryModel>(create: (_) => HistoryModel()),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TP2',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const Home(),
    );
  }
}
