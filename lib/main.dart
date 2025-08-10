import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/abacus_model.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SorobanApp());
}

class SorobanApp extends StatelessWidget {
  const SorobanApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AbacusModel(initialRods: 13),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Soroban PoC',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
