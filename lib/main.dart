import 'package:flutter/material.dart';
// import 'package:flutter_inventory_kel_4/pages/distribution/distribution_list_page.dart';
// import 'package:flutter_inventory_kel_4/pages/inventory/inventory_list_page.dart';
// import 'package:flutter_inventory_kel_4/pages/product/product_list_page.dart';
// import 'package:flutter_inventory_kel_4/pages/user/login_page.dart';
import 'package:flutter_inventory_kel_4/pages/user/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'User Management',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SplashScreen(),
    );
  }
}
