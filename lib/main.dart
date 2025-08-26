import 'package:caisse_restaurant/screens/add_order_screen.dart';
import 'package:caisse_restaurant/services/menu_service.dart';
import 'package:caisse_restaurant/services/order_service.dart';
// import 'package:caisse_restaurant/utils/menu_initializer.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/orders_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // await MenuInitializer.initializeMenu();
  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => OrderService()),
        Provider(create: (_) => MenuService()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caisse Restaurant',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => OrdersListScreen(),
        '/add-order': (context) => AddOrderScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}