import 'package:flutter/material.dart';
import 'package:survey/src/services/local_storage_service.dart';
import 'package:survey/src/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.getInstance();
  runApp(MyApp(storage: storage));
}

class MyApp extends StatelessWidget {
  final LocalStorageService storage;
  const MyApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    final router = createRouter(storage);
    return MaterialApp.router(
      title: 'Survey App',
      theme: ThemeData(primarySwatch: Colors.indigo),
      routerConfig: router,
    );
  }
}
