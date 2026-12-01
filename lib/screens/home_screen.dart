import 'package:flutter/material.dart';

import '../data/person_database.dart';
import 'person_form_screen.dart';
import 'delete_person_screen.dart';
import 'people_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.database});

  final PersonDatabase? database;

  void _openScreen(BuildContext context, int index) {
    Widget screen;

    switch (index) {
      case 1:
        screen = PersonFormScreen(database: database);
        break;
      case 2:
        screen = PeopleListScreen(database: database);
        break;
      case 3:
        screen = DeletePersonScreen(database: database);
        break;
      case 4:
        screen = PeopleListScreen(database: database, allowEditing: true);
        break;
      default:
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.people_outline,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  'People Manager',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Keep personal details in one place.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () => _openScreen(context, 1),
                  icon: const Icon(Icons.person_add_outlined),
                  label: const Text('Add person'),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _openScreen(context, 2),
                  icon: const Icon(Icons.list_alt_outlined),
                  label: const Text('People list'),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _openScreen(context, 3),
                  icon: const Icon(Icons.person_remove_outlined),
                  label: const Text('Delete person'),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _openScreen(context, 4),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit person'),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) => _openScreen(context, index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_add_outlined),
            label: 'Add person',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            label: 'People list',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_remove_outlined),
            label: 'Delete person',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_outlined),
            label: 'Edit person',
          ),
        ],
      ),
    );
  }
}
