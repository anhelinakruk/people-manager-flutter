import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/person.dart';

class PersonDatabase {
  PersonDatabase({this.databasePath});

  static final PersonDatabase instance = PersonDatabase();

  final String? databasePath;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final path = databasePath ?? join(await getDatabasesPath(), 'people.db');
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE people (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL,
            date_of_birth TEXT NOT NULL,
            phone_number TEXT NOT NULL,
            email TEXT NOT NULL,
            address TEXT NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  Future<int> insertPerson(Person person) async {
    final db = await database;
    return db.insert('people', person.toMap());
  }

  Future<List<Person>> getPeople() async {
    final db = await database;
    final rows = await db.query('people', orderBy: 'id DESC');
    return rows.map((row) => Person.fromMap(row)).toList();
  }

  Future<int> updatePerson(Person person) async {
    if (person.id == null) {
      throw ArgumentError('Cannot update a person without an ID.');
    }
    final db = await database;
    final values = person.toMap()..remove('id');
    return db.update('people', values, where: 'id = ?', whereArgs: [person.id]);
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<int> deletePerson(int id) async {
    final db = await database;
    return db.delete('people', where: 'id = ?', whereArgs: [id]);
  }
}
