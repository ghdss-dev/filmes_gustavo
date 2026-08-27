import 'package:filmes_gustavo/src/presenter/stores/movie_store.dart';
import 'package:filmes_gustavo/src/presenter/stores/rental_store.dart';
import 'package:filmes_gustavo/src/presenter/stores/user_store.dart';
import 'package:flutter/material.dart';
import 'package:filmes_gustavo/src/presenter/pages/login_movies.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {

  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserStore()),
        ChangeNotifierProvider(create: (_) => MovieStore()),
        ChangeNotifierProvider(create: (_) => RentalStore()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Api de Filmes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        scaffoldBackgroundColor: Colors.white.withAlpha(190),
      ),
      debugShowCheckedModeBanner: false,
      home: const SignInScreen(),
    );
  }
}


