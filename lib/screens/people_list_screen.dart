import 'package:flutter/material.dart';

import '../data/person_database.dart';
import '../models/person.dart';
import '../widgets/person_card.dart';
import 'person_form_screen.dart';

class PeopleListScreen extends StatefulWidget {
  const PeopleListScreen({super.key, this.database, this.allowEditing = false});

  final PersonDatabase? database;
  final bool allowEditing;

  @override
  State<PeopleListScreen> createState() => _PeopleListScreenState();
}

class _PeopleListScreenState extends State<PeopleListScreen> {
  List<Person> _people = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPeople();
  }

  Future<void> _loadPeople() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final people = await (widget.database ?? PersonDatabase.instance)
          .getPeople();
      if (!mounted) return;
      setState(() => _people = people);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load people. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _editPerson(Person person) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (context) =>
            PersonFormScreen(database: widget.database, person: person),
      ),
    );
    if (!mounted) return;
    await _loadPeople();
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Person updated.')));
    }
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: _loadPeople, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_people.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            widget.allowEditing
                ? 'No people available to edit.'
                : 'No people added yet.',
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _people.length,
      itemBuilder: (context, index) {
        final person = _people[index];
        return PersonCard(
          person: person,
          onEdit: widget.allowEditing ? () => _editPerson(person) : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.allowEditing ? 'Edit person' : 'People list'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadPeople,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody()),
    );
  }
}
