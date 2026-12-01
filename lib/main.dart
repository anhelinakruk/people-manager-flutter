import 'package:flutter/material.dart';

import 'data/person_database.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PeopleApp());
}

class PeopleApp extends StatelessWidget {
  const PeopleApp({super.key, this.database});

  final PersonDatabase? database;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'People Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: HomeScreen(database: database),
    );
  }
}
