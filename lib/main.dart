import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:realm/realm.dart';
import 'pages/splash_page.dart';
import 'providers/item_provider.dart';
import 'services/service_factory.dart';
import 'models/item_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ServiceFactory.initDefault();
  
  // Initialize Realm database
  final config = Configuration.local([ItemModel.schema]);
  final realm = Realm(config);
  RepositoryFactory.initRealm(realm);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ItemProvider()),
      ],
      child: MaterialApp(
        title: '保质期管理',
        theme: ThemeData(primarySwatch: Colors.green),
        home: const SplashPage(),
      ),
    );
  }
}